import Foundation

/// Networking boundary. Implementations use URLSession + async/await.
public protocol NetworkClient {
    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse)
    func download(for request: URLRequest) async throws -> (URL, HTTPURLResponse)
}