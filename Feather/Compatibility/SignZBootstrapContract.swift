import UIKit

/// Defines the work that must be moved out of the current SwiftUI App entry point.
/// Implement this protocol in the app target before switching to a UIKit entry point.
protocol SignZBootstrapContract {
    func prepareApplication(_ application: UIApplication,
                            launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool

    func makeLegacyRootViewController() -> UIViewController

    @available(iOS 13.0, *)
    func makeModernRootViewController() -> UIViewController

    func handleIncomingURL(_ url: URL)
}
