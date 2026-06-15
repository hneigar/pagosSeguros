import SwiftUI

struct LoginView: View {

    @StateObject private var viewModel = LoginViewModel()
    @State private var showRegister = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.spGrayBg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        logo
                            .padding(.top, 56)
                            .padding(.bottom, 36)

                        formSection
                            .padding(.horizontal, 24)

                        socialSection
                            .padding(.horizontal, 24)
                            .padding(.top, 24)

                        registerPrompt
                            .padding(.top, 28)

                        trustBadges
                            .padding(.top, 36)
                            .padding(.bottom, 32)
                    }
                }
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView()
            }
            .fullScreenCover(isPresented: $viewModel.isAuthenticated) {
                // HomeView() — reemplazar cuando esté lista
                Text("¡Bienvenido a SafePay! 🎉")
                    .font(.largeTitle.bold())
            }
        }
    }

    // MARK: - Logo

    private var logo: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.spBlueSoft)
                    .frame(width: 100, height: 100)
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(Color.spBlue)
            }

            Text("SafePay")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.primary)

            Text("Paga seguro. Compra tranquilo.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Form

    private var formSection: some View {
        VStack(spacing: 14) {
            SPTextField(
                placeholder: "Correo electrónico",
                icon: "envelope",
                text: $viewModel.email,
                keyboardType: .emailAddress,
                contentType: .emailAddress
            )

            SPTextField(
                placeholder: "Contraseña",
                icon: "lock",
                text: $viewModel.password,
                contentType: .password,
                isSecure: true
            )

            HStack {
                Spacer()
                Button("¿Olvidaste tu contraseña?") { }
                    .font(.footnote)
                    .foregroundStyle(Color.spBlue)
            }

            if let error = viewModel.errorMessage {
                errorBanner(error)
            }

            SPButton(
                title: "Iniciar sesión",
                isLoading: viewModel.isLoading,
                isEnabled: viewModel.isFormValid
            ) {
                Task { await viewModel.login() }
            }
            .padding(.top, 4)
        }
    }

    // MARK: - Social

    private var socialSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                line
                Text("o continúa con")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize()
                line
            }

            HStack(spacing: 12) {
                socialButton(icon: "g.circle.fill", color: Color(red: 0.85, green: 0.16, blue: 0.13), label: "Google")
                socialButton(icon: "apple.logo",    color: .primary,                                   label: "Apple")
            }
        }
    }

    private var line: some View {
        Rectangle()
            .fill(Color.spBorder)
            .frame(height: 1)
    }

    private func socialButton(icon: String, color: Color, label: String) -> some View {
        Button {
            // OAuth flow
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(label)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.spBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Register prompt

    private var registerPrompt: some View {
        HStack(spacing: 4) {
            Text("¿No tienes cuenta?")
                .foregroundStyle(.secondary)
            Button("Regístrate") { showRegister = true }
                .foregroundStyle(Color.spBlue)
                .fontWeight(.semibold)
        }
        .font(.subheadline)
    }

    // MARK: - Trust badges

    private var trustBadges: some View {
        HStack {
            TrustBadge(icon: "checkmark.shield",  label: "Tus datos\nestán protegidos")
            TrustBadge(icon: "lock.shield",        label: "Transacciones\n100% seguras")
            TrustBadge(icon: "eye.slash.circle",   label: "Prevención\nde fraudes")
        }
        .padding(.horizontal, 24)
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
    LoginView()
}
