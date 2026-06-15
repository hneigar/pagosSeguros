import Foundation
import Combine

@MainActor
final class OTPViewModel: ObservableObject {

    // MARK: - Input
    @Published var code: String = ""

    // MARK: - Output
    @Published var isLoading:      Bool    = false
    @Published var isVerified:     Bool    = false
    @Published var errorMessage:   String? = nil
    @Published var timeRemaining:  Int     = 299    // 04:59
    @Published var canResend:      Bool    = false
    @Published private(set) var session: AuthSession? = nil

    // MARK: - Config
    let email: String
    let digitCount = 6

    // MARK: - Dependencies
    private let repository: AuthRepositoryProtocol
    private var timerTask: Task<Void, Never>?

    init(email: String, repository: AuthRepositoryProtocol = LiveAuthRepository()) {
        self.email      = email
        self.repository = repository
    }

    // MARK: - Computed

    var isCodeComplete: Bool { code.count == digitCount }

    var timeString: String {
        let m = timeRemaining / 60
        let s = timeRemaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    var maskedEmail: String {
        let parts = email.split(separator: "@")
        guard parts.count == 2,
              let name = parts.first, name.count > 2 else { return email }
        let visible = String(name.prefix(2))
        let hidden  = String(repeating: "*", count: max(0, name.count - 2))
        return "\(visible)\(hidden)@\(parts[1])"
    }

    // MARK: - Lifecycle

    func startTimer() {
        timerTask?.cancel()
        timeRemaining = 299
        canResend     = false

        timerTask = Task {
            while timeRemaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                timeRemaining -= 1
            }
            canResend = true
        }
    }

    // MARK: - Actions

    func verify() async {
        guard isCodeComplete else { return }
        errorMessage = nil
        isLoading    = true
        defer { isLoading = false }

        do {
            session    = try await repository.verifyOTP(email: email, code: code)
            timerTask?.cancel()
            isVerified = true
        } catch let error as OTPError {
            errorMessage = error.errorDescription
            code         = ""
        } catch {
            errorMessage = OTPError.networkError.errorDescription
        }
    }

    func resend() async {
        guard canResend else { return }
        errorMessage = nil
        do {
            try await repository.resendOTP(email: email)
            startTimer()
        } catch {
            errorMessage = OTPError.networkError.errorDescription
        }
    }
}
