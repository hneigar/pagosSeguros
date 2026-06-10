import Foundation

// MARK: - DTOs

private struct LoginRequestDTO: Encodable {
    let email: String
    let password: String
}

private struct LoginResponseDTO: Decodable {
    let token: String
    let email: String
}

private struct APIErrorDTO: Decodable {
    let code: String
    let message: String
}

// MARK: - Live repository

final class LiveAuthRepository: AuthRepositoryProtocol {

    private let session: URLSession
    private let baseURL: URL
    private let decoder: JSONDecoder

    init(
        baseURL: URL = URL(string: "https://api.safepay.com/v1")!,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    // MARK: AuthRepositoryProtocol

    func login(credentials: LoginCredentials) async throws -> AuthSession {
        let endpoint = baseURL.appendingPathComponent("auth/login")

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = LoginRequestDTO(email: credentials.email, password: credentials.password)
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw LoginError.networkError
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw LoginError.networkError
        }

        switch httpResponse.statusCode {
        case 200...299:
            let dto = try decoder.decode(LoginResponseDTO.self, from: data)
            return AuthSession(token: dto.token, userEmail: dto.email)

        case 401:
            throw LoginError.invalidCredentials

        default:
            throw LoginError.networkError
        }
    }
}
