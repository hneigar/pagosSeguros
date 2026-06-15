import Foundation

// MARK: - Configurable mock responses

enum MockLoginResponse {
    case success(AuthSession)
    case failure(LoginError)
}

enum MockRegisterResponse {
    case success(email: String)
    case failure(RegisterError)
}

enum MockOTPResponse {
    case success(AuthSession)
    case failure(OTPError)
}

// MARK: - Mock

/// In-memory repository used for unit tests and SwiftUI Previews.
final class MockAuthRepository: AuthRepositoryProtocol {

    // MARK: Configuration
    var loginResponse:    MockLoginResponse
    var registerResponse: MockRegisterResponse
    var otpResponse:      MockOTPResponse
    var simulatedDelay:   TimeInterval

    // MARK: Call tracking
    private(set) var loginCallCount:    Int = 0
    private(set) var registerCallCount: Int = 0
    private(set) var otpCallCount:      Int = 0
    private(set) var resendCallCount:   Int = 0

    private(set) var lastLoginCredentials:    LoginCredentials?
    private(set) var lastRegisterCredentials: RegisterCredentials?
    private(set) var lastOTPCode:             String?
    private(set) var lastResendEmail:         String?

    // MARK: Init
    init(
        loginResponse:    MockLoginResponse    = .success(AuthSession(token: "mock-token-abc123",
                                                                      userEmail: "demo@safepay.com")),
        registerResponse: MockRegisterResponse = .success(email: "demo@safepay.com"),
        otpResponse:      MockOTPResponse      = .success(AuthSession(token: "mock-token-otp-xyz",
                                                                      userEmail: "demo@safepay.com")),
        simulatedDelay:   TimeInterval         = 0.0
    ) {
        self.loginResponse    = loginResponse
        self.registerResponse = registerResponse
        self.otpResponse      = otpResponse
        self.simulatedDelay   = simulatedDelay
    }

    // MARK: AuthRepositoryProtocol

    func login(credentials: LoginCredentials) async throws -> AuthSession {
        loginCallCount += 1
        lastLoginCredentials = credentials
        try await delay()
        switch loginResponse {
        case .success(let session): return session
        case .failure(let error):   throw error
        }
    }

    func register(credentials: RegisterCredentials) async throws -> String {
        registerCallCount += 1
        lastRegisterCredentials = credentials
        try await delay()
        switch registerResponse {
        case .success(let email): return email
        case .failure(let error): throw error
        }
    }

    func verifyOTP(email: String, code: String) async throws -> AuthSession {
        otpCallCount += 1
        lastOTPCode = code
        try await delay()
        switch otpResponse {
        case .success(let session): return session
        case .failure(let error):   throw error
        }
    }

    func resendOTP(email: String) async throws {
        resendCallCount += 1
        lastResendEmail = email
        try await delay()
    }

    // MARK: Private
    private func delay() async throws {
        guard simulatedDelay > 0 else { return }
        try await Task.sleep(for: .seconds(simulatedDelay))
    }

    // MARK: Convenience factories
    static var successMock: MockAuthRepository { MockAuthRepository() }

    static var invalidCredentialsMock: MockAuthRepository {
        MockAuthRepository(loginResponse: .failure(.invalidCredentials))
    }

    static var networkErrorMock: MockAuthRepository {
        MockAuthRepository(loginResponse: .failure(.networkError))
    }

    static var emailAlreadyExistsMock: MockAuthRepository {
        MockAuthRepository(registerResponse: .failure(.emailAlreadyExists))
    }

    static var invalidOTPMock: MockAuthRepository {
        MockAuthRepository(otpResponse: .failure(.invalidCode))
    }

    static func slowSuccessMock(delay: TimeInterval = 1.5) -> MockAuthRepository {
        MockAuthRepository(simulatedDelay: delay)
    }
}
