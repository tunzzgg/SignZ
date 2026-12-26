import UIKit

/// Runtime version checks shared by SignZ's compatibility layer.
enum SignZCompatibility {
    static var isIOS13OrNewer: Bool {
        if #available(iOS 13.0, *) { return true }
        return false
    }

    static var isIOS14OrNewer: Bool {
        if #available(iOS 14.0, *) { return true }
        return false
    }

    static var isIOS15OrNewer: Bool {
        if #available(iOS 15.0, *) { return true }
        return false
    }

    static var isIOS16OrNewer: Bool {
        if #available(iOS 16.0, *) { return true }
        return false
    }

    static var interfaceStyle: UIUserInterfaceStyle {
        if #available(iOS 13.0, *) {
            return UIScreen.main.traitCollection.userInterfaceStyle
        }
        return .light
    }
}
