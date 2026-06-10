import Testing
@testable import SafePay

// MARK: - Helpers

extension LoginViewModel {
    /// Convenience: set both fields and await login in one call.
    func fillAndLogin(email: String, password: String) async {
        self.email = email
        self.password = password
        await login()
    }
}

// MARK: ─────────────────────────────────────────────────────────────────────
// MARK: MockAuthRepository — behaviour tests
// MARK: ─────────────────────────────────────────────────────────────────────

@Suite("MockAuthRepository")
struct MockAuthRepositoryTests {

    @Test("Success — returns configured session")
    func successReturnsSession() async throws {
        let expectedSession = AuthSession(token: "tok-1", userEmail: "a@b.com")
        let mock = MockAuthRepository(response: .success(expectedSession))

        let result = try await mock.login(
            credentials: LoginCredentials(email: "a@b.com", password: "pass")
        )

        #expect(result == expectedSession)
    }

    @Test("Failure — throws configured LoginError")
    func failureThrowsError() async throws {
        let mock = MockAuthRepository(response: .failure(.invalidCredentials))

        await #expect(throws: LoginError.invalidCredentials) {
            try await mock.login(
                credentials: LoginCredentials(email: "x@x.com", password: "wrong")
            )
        }
    }

    @Test("Call tracking — records invocation count and last credentials")
    func callTracking() async throws {
        let mock = MockAuthRepository.successMock
        let creds = LoginCredentials(email: "track@test.com", password: "abc")

        _ = try? await mock.login(credentials: creds)
        _ = try? await mock.login(credentials: creds)

        #expect(mock.loginCallCount == 2)
        #expect(mock.lastCredentials?.email == "track@test.com")
    }
}

// MARK: ─────────────────────────────────────────────────────────────────────
// MARK: LoginViewModel — validation tests
// MARK: ─────────────────────────────────────────────────────────────────────

@Suite("LoginViewModel — Validation")
struct LoginViewModelValidationTests {

    @Test("Empty email shows emptyFields error")
    func emptyEmailShowsError() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await vm.fillAndLogin(email: "", password: "123456")
        let error = await vm.errorMessage
        #expect(error == LoginError.emptyFields.errorDescription)
    }

    @Test("Empty password shows emptyFields error")
    func emptyPasswordShowsError() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await vm.fillAndLogin(email: "user@test.com", password: "")
        let error = await vm.errorMessage
        #expect(error == LoginError.emptyFields.errorDescription)
    }

    @Test("Whitespace-only email shows emptyFields error")
    func whitespaceEmailShowsError() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await vm.fillAndLogin(email: "   ", password: "password")
        let error = await vm.errorMessage
        #expect(error == LoginError.emptyFields.errorDescription)
    }

    @Test("Bad email format shows invalidEmail error", arguments: [
        "notAnEmail",
        "missing@",
        "@nodomain.com",
        "spaces in@email.com",
        "double@@domain.com"
    ])
    func badEmailFormatShowsError(email: String) async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await vm.fillAndLogin(email: email, password: "password")
        let error = await vm.errorMessage
        #expect(error == LoginError.invalidEmail.errorDescription)
    }

    @Test("Valid emails pass format validation", arguments: [
        "user@example.com",
        "user.name+tag@sub.domain.org",
        "user123@company.io"
    ])
    func validEmailPassesValidation(email: String) async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await vm.fillAndLogin(email: email, password: "password")
        let error = await vm.errorMessage
        #expect(error == nil)
    }

    @Test("isFormValid is false when fields are empty")
    func isFormValidFalseWhenEmpty() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        let valid = await vm.isFormValid
        #expect(valid == false)
    }

    @Test("isFormValid is true when both fields have content")
    func isFormValidTrueWhenFilled() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await MainActor.run {
            vm.email = "user@test.com"
            vm.password = "pass"
        }
        let valid = await vm.isFormValid
        #expect(valid == true)
    }
}

// MARK: ─────────────────────────────────────────────────────────────────────
// MARK: LoginViewModel — success flow
// MARK: ─────────────────────────────────────────────────────────────────────

@Suite("LoginViewModel — Success Flow")
struct LoginViewModelSuccessTests {

    @Test("Successful login sets isAuthenticated to true")
    func successSetsAuthenticated() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await vm.fillAndLogin(email: "user@test.com", password: "password")
        let authenticated = await vm.isAuthenticated
        #expect(authenticated == true)
    }

    @Test("Successful login stores session token")
    func successStoresSession() async {
        let expectedSession = AuthSession(token: "tok-xyz", userEmail: "user@test.com")
        let mock = MockAuthRepository(response: .success(expectedSession))
        let vm = await LoginViewModel(repository: mock)

        await vm.fillAndLogin(email: "user@test.com", password: "password")

        let session = await vm.session
        #expect(session?.token == "tok-xyz")
        #expect(session?.userEmail == "user@test.com")
    }

    @Test("Successful login clears errorMessage")
    func successClearsError() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await vm.fillAndLogin(email: "user@test.com", password: "password")
        let error = await vm.errorMessage
        #expect(error == nil)
    }

    @Test("Repository receives correct credentials")
    func repositoryReceivesCredentials() async {
        let mock = MockAuthRepository.successMock
        let vm = await LoginViewModel(repository: mock)

        await vm.fillAndLogin(email: "check@test.com", password: "mypass")

        #expect(mock.lastCredentials?.email == "check@test.com")
        #expect(mock.lastCredentials?.password == "mypass")
    }

    @Test("isLoading is false after login completes")
    func isLoadingFalseAfterLogin() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.successMock)
        await vm.fillAndLogin(email: "user@test.com", password: "password")
        let loading = await vm.isLoading
        #expect(loading == false)
    }
}

// MARK: ─────────────────────────────────────────────────────────────────────
// MARK: LoginViewModel — failure flows
// MARK: ─────────────────────────────────────────────────────────────────────

@Suite("LoginViewModel — Failure Flows")
struct LoginViewModelFailureTests {

    @Test("Invalid credentials error is shown")
    func invalidCredentialsShowsError() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.invalidCredentialsMock)
        await vm.fillAndLogin(email: "user@test.com", password: "wrongpass")
        let error = await vm.errorMessage
        #expect(error == LoginError.invalidCredentials.errorDescription)
    }

    @Test("Network error is shown")
    func networkErrorShowsError() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.networkErrorMock)
        await vm.fillAndLogin(email: "user@test.com", password: "password")
        let error = await vm.errorMessage
        #expect(error == LoginError.networkError.errorDescription)
    }

    @Test("Failed login does NOT set isAuthenticated")
    func failedLoginDoesNotAuthenticate() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.invalidCredentialsMock)
        await vm.fillAndLogin(email: "user@test.com", password: "password")
        let authenticated = await vm.isAuthenticated
        #expect(authenticated == false)
    }

    @Test("Failed login does NOT store session")
    func failedLoginDoesNotStoreSession() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.invalidCredentialsMock)
        await vm.fillAndLogin(email: "user@test.com", password: "password")
        let session = await vm.session
        #expect(session == nil)
    }

    @Test("isLoading is false after failed login")
    func isLoadingFalseAfterFailure() async {
        let vm = await LoginViewModel(repository: MockAuthRepository.networkErrorMock)
        await vm.fillAndLogin(email: "user@test.com", password: "password")
        let loading = await vm.isLoading
        #expect(loading == false)
    }
}

// MARK: ─────────────────────────────────────────────────────────────────────
// MARK: LoginViewModel — resetState
// MARK: ─────────────────────────────────────────────────────────────────────

@Suite("LoginViewModel — Reset State")
struct LoginViewModelResetTests {

    @Test("resetState clears all fields and flags")
    func resetClearsEverything() async {
        let mock = MockAuthRepository.successMock
        let vm = await LoginViewModel(repository: mock)

        await vm.fillAndLogin(email: "user@test.com", password: "password")
        await vm.resetState()

        let email        = await vm.email
        let password     = await vm.password
        let authenticated = await vm.isAuthenticated
        let error        = await vm.errorMessage
        let session      = await vm.session

        #expect(email == "")
        #expect(password == "")
        #expect(authenticated == false)
        #expect(error == nil)
        #expect(session == nil)
    }
}
