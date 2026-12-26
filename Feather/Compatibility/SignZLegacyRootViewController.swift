import UIKit

/// UIKit tab shell for iOS 12.
/// Inject the real SignZ view controllers; this class intentionally does not create
/// fake Sources/Library/Signing screens or duplicate business logic.
final class SignZLegacyRootViewController: UITabBarController {
    init(viewControllers: [UIViewController]) {
        super.init(nibName: nil, bundle: nil)
        self.viewControllers = viewControllers
        configureTabBar()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureTabBar()
    }

    private func configureTabBar() {
        tabBar.isTranslucent = true
        tabBar.tintColor = UIColor(red: 31.0 / 255.0,
                                   green: 99.0 / 255.0,
                                   blue: 235.0 / 255.0,
                                   alpha: 1.0)
        tabBar.barTintColor = UIColor.white
        tabBar.backgroundColor = UIColor(white: 0.97, alpha: 1.0)
    }
}
