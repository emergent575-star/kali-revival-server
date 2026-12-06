import Foundation

struct LoginResponse: Decodable {
    let success: Bool
    let user: RevivalUser?
    let token: String?
    let message: String?
}

struct MeResponse: Decodable {
    let success: Bool
    let user: RevivalUser?
    let message: String?
}

struct RevivalUser: Decodable {
    let id: Int
    let username: String
}

enum APIError: LocalizedError {
    case invalidResponse
    case serverMessage(String)
    case missingToken

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The server returned an unexpected response."
        case .serverMessage(let message): return message
        case .missingToken: return "The server did not return a login token."
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private let baseURL = URL(string: "https://kali-revival-server.emergent575.workers.dev")!
    private init() {}

    func login(username: String, password: String) async throws -> (RevivalUser, String) {
        var request = URLRequest(url: baseURL.appendingPathComponent("api/login"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "username": username,
            "password": password
        ])
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        let result = try JSONDecoder().decode(LoginResponse.self, from: data)
        guard (200...299).contains(http.statusCode), result.success else {
            throw APIError.serverMessage(result.message ?? "Login failed.")
        }
        guard let user = result.user, let token = result.token else { throw APIError.missingToken }
        return (user, token)
    }

    func currentUser(token: String) async throws -> RevivalUser {
        var request = URLRequest(url: baseURL.appendingPathComponent("api/me"))
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        let result = try JSONDecoder().decode(MeResponse.self, from: data)
        guard (200...299).contains(http.statusCode), result.success, let user = result.user else {
            throw APIError.serverMessage(result.message ?? "Your session is no longer valid.")
        }
        return user
    }
}
