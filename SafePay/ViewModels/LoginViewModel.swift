import Foundation
import Combine

@MainActor
final class LoginViewModel: ObservableObject {

    // MARK: - Input
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isPasswordVisible: Bool = false

    // MARK: - Output
    @Published var isLoading: Bool = false
    @Published var isAuthenticated: Bool = false
    @Published var errorMessage: String? = nil
    @Published private(set) var session: AuthSession? = nil

    // MARK: - Dependencies
    private let repository: AuthRepositoryProtocol

    // MARK: - Init

    init(repository: AuthRepositoryProtocol = LiveAuthRepository()) {
        self.repository = repository
    }

    // MARK: - Validation

    var isFormValid: Bool {
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        !password.isEmpty
    }

    private func validate() throws {
        guard isFormValid else { throw LoginError.emptyFields }

        let emailRegex = /^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$/
        guard email.wholeMatch(of: emailRegex) != nil else { throw LoginError.invalidEmail }
    }

    // MARK: - Actions

    func login() async {
        errorMessage = nil
        do {
            try validate()
            isLoading = true
            defer { isLoading = false }

            let credentials = LoginCredentials(email: email, password: password)
            session = try await repository.login(credentials: credentials)
            isAuthenticated = true

        } catch let error as LoginError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = LoginError.networkError.errorDescription
        }
    }

    func resetState() {
        email = ""
        password = ""
        errorMessage = nil
        isAuthenticated = false
        session = nil
    }
}
