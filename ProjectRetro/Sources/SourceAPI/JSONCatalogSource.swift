import Foundation

/// A read-only JSON catalog source. The response shape is explicit and
/// conservative: `games` with `id`, `title`, optional `system`, `artwork`,
/// `summary`, `downloadURL`, `checksum`, and `license`.
public final class JSONCatalogSource: GameSource, DownloadableGameSource, @unchecked Sendable {
    private let source: Source
    private let network: any NetworkClient

    public init(source: Source, network: any NetworkClient) {
        self.source = source
        self.network = network
    }

    public var id: String { source.id }
    public var name: String { source.name }

    public var capabilities: SourceCapabilities {
        SourceCapabilities(
            canReadMetadata: true,
            canReadArtwork: true,
            canDownload: source.url != nil,
            declaredLicense: "Unverified",
            verificationLevel: .unverified,
            metadataIsVerified: false
        )
    }

    public func search(query: String) async throws -> [SourceGame] {
        let catalog = try await fetchCatalog()
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return catalog.games.compactMap { game in
            let matches = trimmed.isEmpty
                || game.title.localizedStandardContains(trimmed)
                || (game.system ?? "").localizedStandardContains(trimmed)
            guard matches else { return nil }
            return SourceGame(
                id: game.id,
                title: game.title,
                systemID: game.system,
                artworkURL: game.artwork,
                summary: game.summary,
                sourceID: source.id,
                checksum: game.checksum,
                license: game.license,
                downloadURL: game.downloadURL
            )
        }
    }

    public func fetchDetails(id: String) async throws -> SourceGame {
        let catalog = try await fetchCatalog()
        guard let game = catalog.games.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        return SourceGame(
            id: game.id,
            title: game.title,
            systemID: game.system,
            artworkURL: game.artwork,
            summary: game.summary,
            sourceID: source.id,
            checksum: game.checksum,
            license: game.license,
            downloadURL: game.downloadURL
        )
    }

    public func downloadURL(for game: SourceGame) async throws -> URL {
        if let url = game.downloadURL {
            return url
        }
        let details = try await fetchDetails(for: game.id)
        guard let url = details.downloadURL else {
            throw AppError.downloadFailed("This catalog entry has no download URL.")
        }
        return url
    }

    private func fetchCatalog() async throws -> CatalogResponse {
        guard let baseURL = source.url else {
            throw AppError.sourceUnavailable("\(name) is missing a catalog URL.")
        }
        var request = URLRequest(url: baseURL)
        request.timeoutInterval = 20
        let (data, response) = try await network.data(for: request)
        guard (200..<300).contains(response.statusCode) else {
            throw AppError.network("The catalog returned HTTP \(response.statusCode).")
        }
        do {
            return try JSONDecoder().decode(CatalogResponse.self, from: data)
        } catch {
            throw AppError.network("The catalog JSON does not match the expected shape.")
        }
    }
}

private struct CatalogResponse: Decodable {
    let games: [CatalogGame]
}

private struct CatalogGame: Decodable {
    let id: String
    let title: String
    let system: String?
    let artwork: URL?
    let summary: String?
    let downloadURL: URL?
    let checksum: String?
    let license: String?
}