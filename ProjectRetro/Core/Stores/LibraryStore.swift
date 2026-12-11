import Foundation

public protocol LibraryStore {
    func games() -> [Game]
    func game(id: UUID) -> Game?
    func files() -> [GameFile]
    func collections() -> [GameCollection]
    func games(in collectionID: UUID) -> [Game]
    func importGame(from url: URL, displayName: String?) throws -> ImportOutcome
    func attachFile(from url: URL, displayName: String?, to gameID: UUID) throws -> ImportOutcome
    func addManualGame(title: String, systemID: String, summary: String?, region: String?) throws -> Game
    func addCollection(name: String) throws -> GameCollection
    func removeCollection(id: UUID) throws
    func addGameToCollection(gameID: UUID, collectionID: UUID) throws
    func removeGameFromCollection(gameID: UUID, collectionID: UUID) throws
    func setCaseArtwork(_ url: URL, for gameID: UUID) throws
    func recordPlayTime(milliseconds: Int64, for gameID: UUID) throws
    func removeGame(id: UUID) throws
    func replaceGames(_ games: [Game]) throws
    func updateGame(_ game: Game) throws
    func reset() throws
}

public enum ImportOutcome: Equatable {
    case added(Game)
    case duplicate(Game)
}

public struct CollectionMembership: Equatable, Sendable {
    public let gameID: UUID
    public let collectionID: UUID

    public init(gameID: UUID, collectionID: UUID) {
        self.gameID = gameID
        self.collectionID = collectionID
    }
}

public final class JSONLibraryStore: LibraryStore {
    private let fileStorage: ManagedFileStorage
    private let database: any Database
    private let logger: any RetroLogger
    private let store: JSONFileStore<LibraryData>
    private var data: LibraryData

    public init(fileStorage: ManagedFileStorage, database: any Database, logger: any RetroLogger) {
        self.fileStorage = fileStorage
        self.database = database
        self.logger = logger
        self.store = JSONFileStore(fileName: "library.json")
        self.data = store.load() ?? LibraryData()
    }

    public func games() -> [Game] {
        data.games.sorted { lhs, rhs in
            let lhsFavorites = lhs.isFavorite ? 1 : 0
            let rhsFavorites = rhs.isFavorite ? 1 : 0
            if lhsFavorites != rhsFavorites {
                return lhsFavorites > rhsFavorites
            }
            return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        }
    }

    public func game(id: UUID) -> Game? {
        data.games.first { $0.id == id }
    }

    public func files() -> [GameFile] {
        data.files.sorted { $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending }
    }

    public func collections() -> [GameCollection] {
        data.collections.sorted { lhs, rhs in
            if lhs.sortOrder != rhs.sortOrder {
                return lhs.sortOrder < rhs.sortOrder
            }
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }

    public func games(in collectionID: UUID) -> [Game] {
        let collection = data.collections.first { $0.id == collectionID }
        guard let collection else { return [] }
        let ids = Set(collection.gameIDs)
        return data.games.filter { ids.contains($0.id) }.sorted { lhs, rhs in
            lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        }
    }

    public func importGame(from url: URL, displayName: String?) throws -> ImportOutcome {
        guard let accessing = url.startAccessingSecurityScopedResource() else {
            throw AppError.storage("Could not access the selected file.")
        }
        defer { url.stopAccessingSecurityScopedResource() }
        return try importAsset(from: url, displayName: displayName)
    }

    public func attachFile(from url: URL, displayName: String?, to gameID: UUID) throws -> ImportOutcome {
        guard let accessing = url.startAccessingSecurityScopedResource() else {
            throw AppError.storage("Could not access the selected file.")
        }
        defer { url.stopAccessingSecurityScopedResource() }
        return try attachAsset(from: url, displayName: displayName, to: gameID)
    }

    public func addManualGame(
        title: String,
        systemID: String,
        summary: String?,
        region: String?
    ) throws -> Game {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw AppError.validation("Give the game a title.")
        }
        guard SystemCatalog.system(id: systemID) != nil else {
            throw AppError.validation("Choose a system for the game.")
        }
        let game = Game(
            id: UUID(),
            title: trimmed,
            systemID: systemID,
            artworkURL: nil,
            caseArtworkURL: nil,
            summary: summary?.isEmpty == true ? nil : summary,
            region: region?.isEmpty == true ? nil : region,
            isFavorite: false,
            playtimeMilliseconds: 0,
            lastPlayedAt: nil,
            fileIDs: []
        )
        data.games.append(game)
        try save()
        return game
    }

    public func addCollection(name: String) throws -> GameCollection {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw AppError.validation("Give the collection a name.")
        }
        let collection = GameCollection(
            id: UUID(),
            name: trimmed,
            gameIDs: [],
            sortOrder: data.collections.count
        )
        data.collections.append(collection)
        try save()
        return collection
    }

    public func removeCollection(id: UUID) throws {
        guard let index = data.collections.firstIndex(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        data.collections.remove(at: index)
        try save()
    }

    public func addGameToCollection(gameID: UUID, collectionID: UUID) throws {
        guard data.games.contains(where: { $0.id == gameID }),
              let index = data.collections.firstIndex(where: { $0.id == collectionID })
        else {
            throw AppError.notFound
        }
        if !data.collections[index].gameIDs.contains(gameID) {
            data.collections[index].gameIDs.append(gameID)
            try save()
        }
    }

    public func removeGameFromCollection(gameID: UUID, collectionID: UUID) throws {
        guard let index = data.collections.firstIndex(where: { $0.id == collectionID }) else {
            throw AppError.notFound
        }
        data.collections[index].gameIDs.removeAll { $0 == gameID }
        try save()
    }

    public func setCaseArtwork(_ url: URL, for gameID: UUID) throws {
        guard let index = data.games.firstIndex(where: { $0.id == gameID }) else {
            throw AppError.notFound
        }
        guard let accessing = url.startAccessingSecurityScopedResource() else {
            throw AppError.storage("Could not access the selected image.")
        }
        defer { url.stopAccessingSecurityScopedResource() }
        let previousArtwork = data.games[index].caseArtworkURL
        let managedURL = try fileStorage.copyIntoManagedStorage(url)
        data.games[index].caseArtworkURL = managedURL
        data.games[index].updatedAt = Date()
        try save()
        if let previousArtwork,
           previousArtwork != managedURL,
           fileStorage.isManaged(previousArtwork)
        {
            try? fileStorage.removeManagedFile(at: previousArtwork)
        }
    }

    public func recordPlayTime(milliseconds: Int64, for gameID: UUID) throws {
        guard let index = data.games.firstIndex(where: { $0.id == gameID }) else {
            throw AppError.notFound
        }
        data.games[index].playtimeMilliseconds += max(0, milliseconds)
        data.games[index].lastPlayedAt = Date()
        data.games[index].updatedAt = Date()
        try save()
    }

    public func removeGame(id: UUID) throws {
        guard let game = data.games.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        let fileIDs = Set(game.fileIDs)
        for file in data.files where fileIDs.contains(file.id) {
            try? fileStorage.removeManagedFile(at: file.url)
        }
        if let artwork = game.artworkURL, fileStorage.isManaged(artwork) {
            try? fileStorage.removeManagedFile(at: artwork)
        }
        if let artwork = game.caseArtworkURL, fileStorage.isManaged(artwork) {
            try? fileStorage.removeManagedFile(at: artwork)
        }
        data.files.removeAll { fileIDs.contains($0.id) }
        data.games.removeAll { $0.id == id }
        data.collections.forEach { collection in
            collection.gameIDs.removeAll { $0 == id }
        }
        try save()
    }

    public func replaceGames(_ games: [Game]) throws {
        data.games = games
        try save()
    }

    public func updateGame(_ game: Game) throws {
        guard let index = data.games.firstIndex(where: { $0.id == game.id }) else {
            throw AppError.notFound
        }
        data.games[index] = game
        try save()
    }

    public func reset() throws {
        for file in data.files {
            try? fileStorage.removeManagedFile(at: file.url)
        }
        for game in data.games {
            if let artwork = game.artworkURL, fileStorage.isManaged(artwork) {
                try? fileStorage.removeManagedFile(at: artwork)
            }
            if let artwork = game.caseArtworkURL, fileStorage.isManaged(artwork) {
                try? fileStorage.removeManagedFile(at: artwork)
            }
        }
        data = LibraryData()
        try save()
    }

    private func importAsset(from url: URL, displayName: String?) throws -> ImportOutcome {
        let checksum = try Checksum.sha256(url: url)
        if let existingFile = data.files.first(where: { $0.checksum == checksum }),
           let existingGame = data.games.first(where: { $0.id == existingFile.gameID })
        {
            return .duplicate(existingGame)
        }
        let bookmark = try fileStorage.makeBookmark(for: url)
        let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
        let sizeBytes = (attributes[.size] as? UInt64) ?? 0
        let managedURL = try fileStorage.copyIntoManagedStorage(url)
        let name = (displayName?.isEmpty == false) ? displayName! : url.deletingPathExtension().lastPathComponent
        let file = GameFile(
            id: UUID(),
            gameID: UUID(),
            displayName: name,
            url: managedURL,
            bookmarkData: bookmark,
            format: url.pathExtension,
            sizeBytes: sizeBytes,
            checksum: checksum,
            isManagedCopy: true
        )
        let game = Game(
            id: UUID(),
            title: name,
            systemID: SystemCatalog.detectSystem(forExtension: url.pathExtension) ?? "gb",
            artworkURL: nil,
            caseArtworkURL: nil,
            summary: nil,
            region: nil,
            isFavorite: false,
            playtimeMilliseconds: 0,
            lastPlayedAt: nil,
            fileIDs: [file.id]
        )
        file.gameID = game.id
        data.files.append(file)
        data.games.append(game)
        try save()
        return .added(game)
    }

    private func attachAsset(from url: URL, displayName: String?, to gameID: UUID) throws -> ImportOutcome {
        guard let gameIndex = data.games.firstIndex(where: { $0.id == gameID }) else {
            throw AppError.notFound
        }
        let checksum = try Checksum.sha256(url: url)
        if let existingFile = data.files.first(where: { $0.checksum == checksum }),
           let existingGame = data.games.first(where: { $0.id == existingFile.gameID })
        {
            return .duplicate(existingGame)
        }
        let bookmark = try fileStorage.makeBookmark(for: url)
        let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
        let sizeBytes = (attributes[.size] as? UInt64) ?? 0
        let managedURL = try fileStorage.copyIntoManagedStorage(url)
        let name = (displayName?.isEmpty == false) ? displayName! : url.lastPathComponent
        let file = GameFile(
            id: UUID(),
            gameID: gameID,
            displayName: name,
            url: managedURL,
            bookmarkData: bookmark,
            format: url.pathExtension,
            sizeBytes: sizeBytes,
            checksum: checksum,
            isManagedCopy: true
        )
        data.files.append(file)
        data.games[gameIndex].fileIDs.append(file.id)
        data.games[gameIndex].updatedAt = Date()
        try save()
        return .added(data.games[gameIndex])
    }

    private func save() throws {
        try store.save(data)
    }
}