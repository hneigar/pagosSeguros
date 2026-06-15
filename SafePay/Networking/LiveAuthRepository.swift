import Foundation

// MARK: - DTOs

private struct LoginRequestDTO: Encodable {
    let email: String
    let password: String
}

private struct RegisterRequestDTO: Encodable {
    let fullName: String
    let email: String
    let phone: String
    let password: String
}

private struct OTPRequestDTO: Encodable {
    let email: String
    let code: String
}

private struct ResendOTPRequestDTO: Encodable {
    let email: String
}

private struct LoginResponseDTO: Decodable {
    let token: String
    let email: String
}

private struct RegisterResponseDTO: Decodable {
    let email: String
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
        let dto = LoginRequestDTO(email: credentials.email, password: credentials.password)
        let result: LoginResponseDTO = try await post(path: "auth/login", body: dto)
        return AuthSession(token: result.token, userEmail: result.email)
    }

    func register(credentials: RegisterCredentials) async throws -> String {
        let dto = RegisterRequestDTO(
            fullName: credentials.fullName,
            email:    credentials.email,
            phone:    credentials.phone,
            password: credentials.password
        )
        let result: RegisterResponseDTO = try await post(path: "auth/register", body: dto)
        return result.email
    }

    func verifyOTP(email: String, code: String) async throws -> AuthSession {
        let dto = OTPRequestDTO(email: email, code: code)
        let result: LoginResponseDTO = try await post(path: "auth/verify-otp", body: dto)
        return AuthSession(token: result.token, userEmail: result.email)
    }

    func resendOTP(email: String) async throws {
        let dto = ResendOTPRequestDTO(email: email)
        let _: EmptyResponse = try await post(path: "auth/resend-otp", body: dto)
    }

    // MARK: Generic request

    private func post<Body: Encodable, Response: Decodable>(
        path: String,
        body: Body
    ) async throws -> Response {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw LoginError.networkError
        }

        guard let http = response as? HTTPURLResponse else {
            throw LoginError.networkError
        }

        switch http.statusCode {
        case 200...299:
            return try decoder.decode(Response.self, from: data)
        case 401:
            throw LoginError.invalidCredentials
        case 409:
            throw RegisterError.emailAlreadyExists
        case 422:
            throw OTPError.invalidCode
        default:
            throw LoginError.networkError
        }
    }
}

// Helper for endpoints that return an empty body
private struct EmptyResponse: Decodable {}
