import Foundation
import Combine
import LocalAuthentication

@MainActor
final class PrivacyService: ObservableObject {
    @Published var isUnlocked = false
    @Published var lastErrorMessage: String?

    func authenticate(reason: String = "Unlock Steady") async -> Bool {
        let context = LAContext()
        context.localizedFallbackTitle = ""
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            lastErrorMessage = "Face ID or Touch ID is unavailable on this device."
            return false
        }

        do {
            let success = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
            isUnlocked = success
            return success
        } catch {
            lastErrorMessage = error.localizedDescription
            return false
        }
    }
}
