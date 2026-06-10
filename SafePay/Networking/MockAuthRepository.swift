import Foundation

// MARK: - Configurable mock response

enum MockLoginResponse {
    case success(AuthSession)
    case failure(LoginError)
}

// MARK: - Mock

/// In-memory repository used for unit tests and SwiftUI previews.
/// Configure `response` before calling `login(credentials:)`.
final class MockAuthRepository: AuthRepositoryProtocol {

    // --- Configuration ---

    /// The response that `login` will produce.
    var response: MockLoginResponse

    /// Artificial delay in seconds (mirrors real network latency).
    var simulatedDelay: TimeInterval

    // --- Call tracking ---

    /// Number of times `login` has been invoked.
    private(set) var loginCallCount: Int = 0

    /// Last credentials received.
    private(set) var lastCredentials: LoginCredentials?

    // MARK: Init

    init(
        response: MockLoginResponse = .success(AuthSession(token: "mock-token-abc123",
                                                           userEmail: "demo@safepay.com")),
        simulatedDelay: TimeInterval = 0.0
    ) {
        self.response = response
        self.simulatedDelay = simulatedDelay
    }

    // MARK: AuthRepositoryProtocol

    func login(credentials: LoginCredentials) async throws -> AuthSession {
        loginCallCount += 1
        lastCredentials = credentials

        if simulatedDelay > 0 {
            try await Task.sleep(for: .seconds(simulatedDelay))
        }

        switch response {
        case .success(let session):
            return session
        case .failure(let error):
            throw error
        }
    }

    // MARK: Convenience factories

    static var successMock: MockAuthRepository {
        MockAuthRepository(response: .success(AuthSession(token: "mock-token-abc123",
                                                          userEmail: "demo@safepay.com")))
    }

    static var invalidCredentialsMock: MockAuthRepository {
        MockAuthRepository(response: .failure(.invalidCredentials))
    }

    static var networkErrorMock: MockAuthRepository {
        MockAuthRepository(response: .failure(.networkError))
    }

    static func slowSuccessMock(delay: TimeInterval = 1.5) -> MockAuthRepository {
        MockAuthRepository(
            response: .success(AuthSession(token: "slow-token-xyz", userEmail: "demo@safepay.com")),
            simulatedDelay: delay
        )
    }
}
