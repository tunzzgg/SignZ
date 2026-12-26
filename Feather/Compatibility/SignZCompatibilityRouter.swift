import UIKit

/// Selects the correct root controller without referencing SwiftUI from the iOS 12 path.
/// The app bootstrap must call this only after it has constructed real screen controllers.
enum SignZCompatibilityRouter {
    static func makeRootViewController(
        legacy: () -> UIViewController,
        modern: (() -> UIViewController)?
    ) -> UIViewController {
        if #available(iOS 13.0, *), let modern = modern {
            return modern()
        }
        return legacy()
    }
}
