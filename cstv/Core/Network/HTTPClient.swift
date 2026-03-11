import Foundation

protocol HTTPClient {
    func data(for request: URLRequest) async throws -> Data
}

final class URLSessionHTTPClient: HTTPClient {
    func data(for request: URLRequest) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.requestFailed(statusCode: httpResponse.statusCode)
        }

        return data
    }
}
