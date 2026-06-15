import Foundation

struct RegisterCredentials {
    var fullName: String        = ""
    var email: String           = ""
    var phone: String           = ""
    var password: String        = ""
    var confirmPassword: String = ""
    var acceptedTerms: Bool     = false
}

enum RegisterError: LocalizedError {
    case emptyFields
    case invalidEmail
    case invalidPhone
    case passwordTooShort
    case passwordMismatch
    case termsNotAccepted
    case emailAlreadyExists
    case networkError

    var errorDescription: String? {
        switch self {
        case .emptyFields:        return "Por favor completa todos los campos."
        case .invalidEmail:       return "El formato del correo no es válido."
        case .invalidPhone:       return "Ingresa un número de teléfono válido."
        case .passwordTooShort:   return "La contraseña debe tener al menos 8 caracteres."
        case .passwordMismatch:   return "Las contraseñas no coinciden."
        case .termsNotAccepted:   return "Debes aceptar los Términos y Condiciones."
        case .emailAlreadyExists: return "Este correo ya está registrado."
        case .networkError:       return "Error de red. Intenta de nuevo."
        }
    }
}

enum OTPError: LocalizedError {
    case invalidCode
    case expiredCode
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidCode:  return "El código ingresado es incorrecto."
        case .expiredCode:  return "El código ha expirado. Solicita uno nuevo."
        case .networkError: return "Error de red. Intenta de nuevo."
        }
    }
}
