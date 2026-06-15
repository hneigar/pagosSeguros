import SwiftUI

struct RegisterView: View {

    @StateObject private var viewModel = RegisterViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.spGrayBg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                        .padding(.top, 16)

                    formSection

                    securityBannerSection

                    termsSection

                    if let error = viewModel.errorMessage {
                        errorBanner(error)
                    }

                    SPButton(
                        title: "Registrarme",
                        isLoading: viewModel.isLoading,
                        isEnabled: viewModel.isFormValid
                    ) {
                        Task { await viewModel.register() }
                    }

                    loginPrompt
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
        .navigationDestination(item: $viewModel.registeredEmail) { email in
            OTPVerificationView(email: email)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.spBlueSoft)
                    .frame(width: 84, height: 84)
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(Color.spBlue)
            }

            Text("Crea tu cuenta")
                .font(.title2.bold())

            Text("Únete a SafePay y paga con total seguridad.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Form

    private var formSection: some View {
        VStack(spacing: 12) {
            SPTextField(
                placeholder: "Nombre completo",
                icon: "person",
                text: $viewModel.fullName,
                contentType: .name
            )

            SPTextField(
                placeholder: "Correo electrónico",
                icon: "envelope",
                text: $viewModel.email,
                keyboardType: .emailAddress,
                contentType: .emailAddress
            )

            SPTextField(
                placeholder: "Teléfono móvil",
                icon: "phone",
                text: $viewModel.phone,
                keyboardType: .phonePad,
                contentType: .telephoneNumber
            )

            SPTextField(
                placeholder: "Contraseña",
                icon: "lock",
                text: $viewModel.password,
                contentType: .newPassword,
                isSecure: true
            )

            SPTextField(
                placeholder: "Confirmar contraseña",
                icon: "lock",
                text: $viewModel.confirmPassword,
                contentType: .newPassword,
                isSecure: true
            )
        }
    }

    // MARK: - Security banner

    private var securityBannerSection: some View {
        SecurityBanner(
            message: "Usamos encriptación de extremo a extremo para proteger tu información."
        )
    }

    // MARK: - Terms

    private var termsSection: some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                viewModel.acceptedTerms.toggle()
            } label: {
                Image(systemName: viewModel.acceptedTerms ? "checkmark.square.fill" : "square")
                    .font(.title3)
                    .foregroundStyle(viewModel.acceptedTerms ? Color.spBlue : Color.spBorder)
            }

            Group {
                Text("Acepto los ")
                    .foregroundStyle(.secondary) +
                Text("Términos y Condiciones")
                    .foregroundStyle(Color.spBlue)
                    .underline() +
                Text(" y la ")
                    .foregroundStyle(.secondary) +
                Text("Política de Privacidad")
                    .foregroundStyle(Color.spBlue)
                    .underline()
            }
            .font(.footnote)
        }
    }

    // MARK: - Login prompt

    private var loginPrompt: some View {
        HStack(spacing: 4) {
            Text("¿Ya tienes cuenta?")
                .foregroundStyle(.secondary)
            Button("Inicia sesión") { dismiss() }
                .foregroundStyle(Color.spBlue)
                .fontWeight(.semibold)
        }
        .font(.subheadline)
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
        RegisterView()
    }
}
