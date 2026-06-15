import Foundation
import Combine

@MainActor
final class RegisterViewModel: ObservableObject {

    // MARK: - Input
    @Published var fullName:         String = ""
    @Published var email:            String = ""
    @Published var phone:            String = ""
    @Published var password:         String = ""
    @Published var confirmPassword:  String = ""
    @Published var acceptedTerms:    Bool   = false

    // MARK: - Output
    @Published var isLoading:       Bool    = false
    @Published var errorMessage:    String? = nil
    @Published var registeredEmail: String? = nil   // non-nil → navigate to OTP

    // MARK: - Dependencies
    private let repository: AuthRepositoryProtocol

    init(repository: AuthRepositoryProtocol = MockAuthRepository()) {
        self.repository = repository
    }

    // MARK: - Validation

    var isFormValid: Bool {
        !fullName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.isEmpty &&
        !phone.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        acceptedTerms
    }

    private func validate() throws {
        guard isFormValid else { throw RegisterError.emptyFields }

        let emailRegex = /^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$/
        guard email.wholeMatch(of: emailRegex) != nil else { throw RegisterError.invalidEmail }

        let phoneRegex = /^\+?[0-9]{7,15}$/
        let cleanPhone = phone.replacingOccurrences(of: " ", with: "")
        guard cleanPhone.wholeMatch(of: phoneRegex) != nil else { throw RegisterError.invalidPhone }

        guard password.count >= 8 else { throw RegisterError.passwordTooShort }
        guard password == confirmPassword else { throw RegisterError.passwordMismatch }
        guard acceptedTerms else { throw RegisterError.termsNotAccepted }
    }

    // MARK: - Actions

    func register() async {
        errorMessage = nil
        do {
            try validate()
            isLoading = true
            defer { isLoading = false }

            let credentials = RegisterCredentials(
                fullName:        fullName,
                email:           email,
                phone:           phone,
                password:        password,
                confirmPassword: confirmPassword,
                acceptedTerms:   acceptedTerms
            )
            registeredEmail = try await repository.register(credentials: credentials)

        } catch let error as RegisterError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = RegisterError.networkError.errorDescription
        }
    }

    func resetState() {
        fullName        = ""
        email           = ""
        phone           = ""
        password        = ""
        confirmPassword = ""
        acceptedTerms   = false
        errorMessage    = nil
        registeredEmail = nil
    }
}
