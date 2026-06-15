import SwiftUI

struct OTPVerificationView: View {

    @StateObject private var viewModel: OTPViewModel
    @Environment(\.dismiss) private var dismiss

    init(email: String) {
        _viewModel = StateObject(wrappedValue: OTPViewModel(email: email))
    }

    var body: some View {
        ZStack {
            Color.spGrayBg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    header
                        .padding(.top, 16)

                    otpInputSection

                    countdownSection

                    resendSection

                    if let error = viewModel.errorMessage {
                        errorBanner(error)
                    }

                    SPButton(
                        title: "Verificar",
                        isLoading: viewModel.isLoading,
                        isEnabled: viewModel.isCodeComplete
                    ) {
                        Task { await viewModel.verify() }
                    }

                    securityNote
                        .padding(.bottom, 32)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                }
            }
        }
        .onAppear {
            viewModel.startTimer()
        }
        .fullScreenCover(isPresented: $viewModel.isVerified) {
            // HomeView() — reemplazar cuando esté lista
            Text("¡Cuenta verificada! 🎉")
                .font(.largeTitle.bold())
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(Color.spBlueSoft)
                    .frame(width: 84, height: 84)
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(Color.spBlue)

                // Mail badge
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 28, height: 28)
                    Image(systemName: "envelope.fill")
                        .font(.caption)
                        .foregroundStyle(Color.spBlue)
                }
                .offset(x: 6, y: 6)
            }

            Text("Verifica tu identidad")
                .font(.title2.bold())

            VStack(spacing: 4) {
                Text("Hemos enviado un código de 6 dígitos a")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Text(viewModel.email)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.spBlue)
            }
        }
    }

    // MARK: - OTP input

    private var otpInputSection: some View {
        OTPInputView(code: $viewModel.code)
            .onChange(of: viewModel.code) { _, newCode in
                if newCode.count == viewModel.digitCount {
                    Task { await viewModel.verify() }
                }
            }
    }

    // MARK: - Countdown

    private var countdownSection: some View {
        HStack(spacing: 4) {
            Text("El código expirará en")
                .foregroundStyle(.secondary)
            Text(viewModel.timeString)
                .foregroundStyle(Color.spBlue)
                .fontWeight(.semibold)
                .monospacedDigit()
        }
        .font(.subheadline)
    }

    // MARK: - Resend

    private var resendSection: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "lock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("¿No recibiste el código?")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button {
                Task { await viewModel.resend() }
            } label: {
                Text("Reenviar código")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(viewModel.canResend ? Color.spBlue : Color.secondary)
            }
            .disabled(!viewModel.canResend)
        }
    }

    // MARK: - Security note

    private var securityNote: some View {
        SecurityBanner(
            message: "Tu seguridad es nuestra prioridad. Nunca compartiremos tu código con nadie y no te pediremos información sensible."
        )
    }

    // MARK: - Error banner

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
            Text(message).font(.caption)
        }
        .foregroundStyle(.white)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.gradient, in: RoundedRectangle(cornerRadius: 10))
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

#Preview {
    NavigationStack {
        OTPVerificationView(email: "carlossanchez@email.com")
    }
}
