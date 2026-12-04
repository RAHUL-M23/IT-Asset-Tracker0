import Foundation
import LocalAuthentication

enum BiometricError: LocalizedError {
    case unavailable(String)
    case failed

    var errorDescription: String? {
        switch self {
        case .unavailable(let reason): return reason
        case .failed: return "Biometric authentication failed. Please try again or use your email and password."
        }
    }
}

/// Thin wrapper around LocalAuthentication (Face ID / Touch ID).
struct BiometricService {

    /// Display name of the biometric hardware available on this device.
    var biometryName: String {
        let context = LAContext()
        var error: NSError?
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        switch context.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Biometrics"
        }
    }

    func authenticate(reason: String) async -> Result<Void, BiometricError> {
        let context = LAContext()
        context.localizedCancelTitle = "Use Password"
        var policyError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &policyError) else {
            let message = policyError?.localizedDescription ?? "Biometric authentication is not available on this device."
            return .failure(.unavailable(message))
        }
        do {
            let success = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                                           localizedReason: reason)
            return success ? .success(()) : .failure(.failed)
        } catch {
            return .failure(.unavailable(error.localizedDescription))
        }
    }
}
