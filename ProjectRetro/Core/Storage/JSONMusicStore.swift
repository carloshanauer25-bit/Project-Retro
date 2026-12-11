import Foundation

/// JSON-backed music library. Track files are copied into the same managed
/// storage as games; playlists store track IDs, not file paths.
public final class JSONMusicStore: MusicStore {
    private let fileStorage: ManagedFileStorage
    private let store: JSONFileStore<MusicData>
    private var data: MusicData

    public init(fileStorage: ManagedFileStorage) {
        self.fileStorage = fileStorage
        self.store = JSONFileStore(fileName: "music.json")
        self.data = store.load() ?? MusicData()
    }

    public func tracks() -> [Track] {
        data.tracks.sorted { lhs, rhs in
            lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        }
    }

    public func playlists() -> [Playlist] {
        data.playlists.sorted { lhs, rhs in
            if lhs.sortOrder != rhs.sortOrder {
                return lhs.sortOrder < rhs.sortOrder
            }
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }

    public func addTrack(from url: URL, displayName: String?) throws -> Track {
        let managedURL = try fileStorage.copyIntoManagedStorage(url)
        let title = (displayName?.isEmpty == false) ? displayName! : url.deletingPathExtension().lastPathComponent
        let track = Track(fileURL: managedURL, title: title)
        data.tracks.append(track)
        try save()
        return track
    }

    public func removeTrack(id: UUID) throws {
        guard let track = data.tracks.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        data.tracks.removeAll { $0.id == id }
        for index in data.playlists.indices {
            data.playlists[index].trackIDs.removeAll { $0 == id }
        }
        if fileStorage.isManaged(track.fileURL) {
            try? fileStorage.removeManagedFile(at: track.fileURL)
        }
        try save()
    }

    public func addPlaylist(_ playlist: Playlist) throws {
        data.playlists.append(playlist)
        try save()
    }

    public func removePlaylist(id: UUID) throws {
        guard data.playlists.contains(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        data.playlists.removeAll { $0.id == id }
        try save()
    }

    public func addTrackToPlaylist(trackID: UUID, playlistID: UUID) throws {
        guard data.tracks.contains(where: { $0.id == trackID }),
              let index = data.playlists.firstIndex(where: { $0.id == playlistID })
        else {
            throw AppError.notFound
        }
        if !data.playlists[index].trackIDs.contains(trackID) {
            data.playlists[index].trackIDs.append(trackID)
            try save()
        }
    }

    public func removeTrackFromPlaylist(trackID: UUID, playlistID: UUID) throws {
        guard let index = data.playlists.firstIndex(where: { $0.id == playlistID }) else {
            throw AppError.notFound
        }
        data.playlists[index].trackIDs.removeAll { $0 == trackID }
        try save()
    }

    private func save() throws {
        try store.save(data)
    }
}