import LocalAuthentication

/// The SF Symbol for the biometric sensor that protects private earnings on this device.
enum BiometricSymbol {
    static let name: String = {
        #if os(macOS)
            return "touchid"
        #else
            let context = LAContext()
            _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
            return switch context.biometryType {
            case .touchID: "touchid"
            case .opticID: "opticid"
            default: "faceid"
            }
        #endif
    }()
}
