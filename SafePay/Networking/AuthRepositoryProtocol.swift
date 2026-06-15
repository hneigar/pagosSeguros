import Foundation

// MARK: - Response models

struct AuthSession: Equatable {
    let token: String
    let userEmail: String
}

// MARK: - Protocol

protocol AuthRepositoryProtocol {

    /// Authenticates an existing user.
    func login(credentials: LoginCredentials) async throws -> AuthSession

    /// Registers a new user. Returns the email to which the OTP was sent.
    func register(credentials: RegisterCredentials) async throws -> String

    /// Validates the OTP code for the given email.
    func verifyOTP(email: String, code: String) async throws -> AuthSession

    /// Resends the OTP code to the given email.
    func resendOTP(email: String) async throws
}
