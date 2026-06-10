import Foundation

// MARK: - Response model

struct AuthSession: Equatable {
    let token: String
    let userEmail: String
}

// MARK: - Protocol

protocol AuthRepositoryProtocol {
    /// Attempts login with the supplied credentials.
    /// - Throws: `LoginError` on validation or server failure.
    /// - Returns: An `AuthSession` on success.
    func login(credentials: LoginCredentials) async throws -> AuthSession
}
