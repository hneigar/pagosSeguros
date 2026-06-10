import SwiftUI

struct LoginView: View {

    @StateObject private var viewModel = LoginViewModel()

    var body: some View {
        ZStack {
            background

            ScrollView {
                VStack(spacing: 32) {
                    logo
                    formCard
                }
                .padding(.horizontal, 24)
                .padding(.top, 80)
            }
        }
        .fullScreenCover(isPresented: $viewModel.isAuthenticated) {
            //PostsView()
        }
    }

    // MARK: - Subviews

    private var background: some View {
        LinearGradient(
            colors: [Color(.systemIndigo), Color(.systemPurple).opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var logo: some View {
        VStack(spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 64))
                .foregroundStyle(.white)
                .shadow(radius: 8)

            Text("Bienvenido")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text("Inicia sesión para continuar")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
    }

    private var formCard: some View {
        VStack(spacing: 20) {
            emailField
            passwordField

            if let errorMessage = viewModel.errorMessage {
                errorBanner(message: errorMessage)
            }

            loginButton
            forgotPasswordButton
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.15), radius: 20, y: 10)
    }

    private var emailField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Correo electrónico", systemImage: "envelope")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            TextField("correo@ejemplo.com", text: $viewModel.email)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(12)
                .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 10))
        }
    }

    private var passwordField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Contraseña", systemImage: "key")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack {
                Group {
                    if viewModel.isPasswordVisible {
                        TextField("••••••••", text: $viewModel.password)
                    } else {
                        SecureField("••••••••", text: $viewModel.password)
                    }
                }
                .textContentType(.password)
                .autocorrectionDisabled()

                Button {
                    viewModel.isPasswordVisible.toggle()
                } label: {
                    Image(systemName: viewModel.isPasswordVisible ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 10))
        }
    }

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
            Text(message)
                .font(.caption)
        }
        .foregroundStyle(.white)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.gradient, in: RoundedRectangle(cornerRadius: 10))
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    private var loginButton: some View {
        Button {
            Task { await viewModel.login() }
        } label: {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Iniciar sesión")
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 12))
        .tint(Color(.systemIndigo))
        .disabled(!viewModel.isFormValid || viewModel.isLoading)
        .animation(.easeInOut(duration: 0.2), value: viewModel.isLoading)
    }

    private var forgotPasswordButton: some View {
        Button("¿Olvidaste tu contraseña?") {
            // Navegar a flujo de recuperación
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
    }
}

#Preview {
    LoginView()
}
