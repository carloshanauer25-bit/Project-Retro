import Foundation

/// In-memory source registry backed by `AppSettings.sources`. Creating a new
/// manager is cheap; `updateSources` replaces the current list.
public final class JSONSourceManager: SourceManager, @unchecked Sendable {
    private let network: any NetworkClient
    private var configuredSources: [Source]

    public init(network: any NetworkClient, sources: [Source] = []) {
        self.network = network
        self.configuredSources = sources
    }

    public var sources: [Source] { configuredSources }

    public func updateSources(_ sources: [Source]) {
        configuredSources = sources.filter(\.isEnabled)
    }

    public func source(for identifier: String) -> any GameSource {
        guard let source = configuredSources.first(where: { $0.id == identifier }) else {
            return UnavailableGameSource(identifier: identifier, name: "Unknown source")
        }
        guard source.isEnabled, source.type == .jsonCatalog, let url = source.url else {
            return UnavailableGameSource(identifier: identifier, name: source.name)
        }
        return JSONCatalogSource(source: source, network: network)
    }

    public func search(query: String) async throws -> [SourceGame] {
        let enabled = configuredSources.filter(\.isEnabled)
        let jsonSources = enabled.filter { $0.type == .jsonCatalog }
        guard !jsonSources.isEmpty else {
            throw AppError.sourceUnavailable("Add a catalog source before searching.")
        }
        var results: [SourceGame] = []
        for source in jsonSources {
            let adapter = JSONCatalogSource(source: source, network: network)
            results.append(contentsOf: try await adapter.search(query: query))
        }
        return results
    }

    public func refresh(_ source: Source) async throws {
        guard source.isEnabled, source.type == .jsonCatalog else {
            throw AppError.sourceUnavailable("\(source.name) is not an enabled JSON catalog source.")
        }
        let adapter = JSONCatalogSource(source: source, network: network)
        _ = try await adapter.search(query: "")
    }
}

private struct UnavailableGameSource: GameSource, @unchecked Sendable {
    let identifier: String
    let displayName: String

    init(identifier: String, name: String) {
        self.identifier = identifier
        self.displayName = name
    }

    var id: String { identifier }
    var name: String { displayName }
    var capabilities: SourceCapabilities {
        SourceCapabilities(
            canReadMetadata: false,
            canReadArtwork: false,
            canDownload: false,
            declaredLicense: "Unverified",
            verificationLevel: .unverified,
            metadataIsVerified: false
        )
    }

    func search(query: String) async throws -> [SourceGame] {
        throw AppError.sourceUnavailable("\(displayName) is not a supported catalog source.")
    }

    func fetchDetails(id: String) async throws -> SourceGame {
        throw AppError.sourceUnavailable("\(displayName) is not a supported catalog source.")
    }
}