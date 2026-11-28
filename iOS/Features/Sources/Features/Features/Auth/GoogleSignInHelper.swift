import GoogleSignIn
import UIKit

/// Presenting Google Sign-In touches UIKit (`UIApplication`, scenes, windows) and
/// `GIDSignIn`, all of which are main-actor bound, so the helper runs on the main actor.
@MainActor
enum GoogleSignInHelper {
    static func requestToken() async throws -> String {
        guard let presentingViewController = topViewController() else {
            throw AuthError.missingToken
        }
        return try await withCheckedThrowingContinuation { continuation in
            GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController) { result, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let idToken = result?.user.idToken?.tokenString else {
                    continuation.resume(throwing: AuthError.missingToken)
                    return
                }
                continuation.resume(returning: idToken)
            }
        }
    }

    /// Returns the top-most view controller of the active scene's key window, walking the
    /// `presentedViewController` chain so Google Sign-In presents above any open sheet or modal.
    private static func topViewController() -> UIViewController? {
        let windowScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let activeScene = windowScenes.first { $0.activationState == .foregroundActive } ?? windowScenes.first
        guard var topViewController = activeScene?.keyWindow?.rootViewController else {
            return nil
        }
        while let presentedViewController = topViewController.presentedViewController {
            topViewController = presentedViewController
        }
        return topViewController
    }
}
