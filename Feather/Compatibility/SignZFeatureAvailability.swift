import Foundation

/// Central feature gates. Use these checks before accessing version-specific APIs.
enum SignZFeatureAvailability {
    static var supportsIOS14APIs: Bool {
        if #available(iOS 14.0, *) { return true }
        return false
    }

    static var supportsIOS15APIs: Bool {
        if #available(iOS 15.0, *) { return true }
        return false
    }

    static var supportsIOS16APIs: Bool {
        if #available(iOS 16.0, *) { return true }
        return false
    }
}
