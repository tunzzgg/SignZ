import UIKit

/// Reusable UIKit base for iOS 12 screen implementations.
/// Subclasses should add real feature UI and call existing SignZ services.
class SignZLegacyScreenViewController: UIViewController {
    let screenTitle: String

    init(title: String) {
        self.screenTitle = title
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    required init?(coder: NSCoder) {
        self.screenTitle = "SignZ"
        super.init(coder: coder)
        self.title = screenTitle
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.95, alpha: 1.0)

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = screenTitle
        label.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        label.textColor = UIColor.darkText
        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            label.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24)
        ])
    }
}
