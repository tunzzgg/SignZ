#if canImport(SwiftUI)
import SwiftUI
import UIKit

/// Generic SwiftUI-to-UIKit bridge. Available only on iOS 13 and newer.
/// Pass a fully configured SignZ root view from the app composition layer.
@available(iOS 13.0, *)
enum SignZSwiftUIHost {
    static func make<Content: View>(rootView: Content) -> UIViewController {
        return UIHostingController(rootView: rootView)
    }
}
#endif
