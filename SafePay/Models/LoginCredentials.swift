import Foundation

struct LoginCredentials {
    var email: String
    var password: String
}

enum LoginError: LocalizedError {
    case emptyFields
    case invalidEmail
    case invalidCredentials
    case networkError

    var errorDescription: String? {
        switch self {
        case .emptyFields:         return "Por favor completa todos los campos."
        case .invalidEmail:        return "El formato del correo no es válido."
        case .invalidCredentials:  return "Usuario o contraseña incorrectos."
        case .networkError:        return "Error de red. Intenta de nuevo."
        }
    }
}
