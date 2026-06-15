import SwiftUI

// MARK: - Brand color

extension Color {
    static let spBlue     = Color(red: 0.114, green: 0.396, blue: 0.941)   // #1D65F0
    static let spBlueSoft = Color(red: 0.878, green: 0.918, blue: 0.996)   // #E0EAFE
    static let spGrayBg   = Color(red: 0.965, green: 0.969, blue: 0.976)   // #F6F7F9
    static let spBorder   = Color(red: 0.871, green: 0.882, blue: 0.902)   // #DEE1E6
}

// MARK: - Reusable field

struct SPTextField: View {
    let placeholder: String
    let icon: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var contentType: UITextContentType? = nil
    var isSecure: Bool = false
    @State private var isVisible: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color.spBlue)
                .frame(width: 20)

            Group {
                if isSecure && !isVisible {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                }
            }
            .textContentType(contentType)
            .autocorrectionDisabled()
            .textInputAutocapitalization(keyboardType == .emailAddress ? .never : .words)

            if isSecure {
                Button {
                    isVisible.toggle()
                } label: {
                    Image(systemName: isVisible ? "eye.slash" : "eye")
                        .foregroundStyle(Color(.systemGray3))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.spBorder, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Primary button

struct SPButton: View {
    let title: String
    let isLoading: Bool
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(title).font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
        }
        .background(isEnabled ? Color.spBlue : Color.spBlue.opacity(0.4),
                    in: RoundedRectangle(cornerRadius: 14))
        .foregroundStyle(.white)
        .disabled(!isEnabled || isLoading)
        .animation(.easeInOut(duration: 0.2), value: isLoading)
    }
}

// MARK: - Trust badge

struct TrustBadge: View {
    let icon: String
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.spBlue)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Security info banner

struct SecurityBanner: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.shield.fill")
                .foregroundStyle(Color.spBlue)
                .font(.title3)
            Text(message)
                .font(.caption)
                .foregroundStyle(Color(.systemGray))
        }
        .padding(14)
        .background(Color.spBlueSoft, in: RoundedRectangle(cornerRadius: 12))
    }
}
