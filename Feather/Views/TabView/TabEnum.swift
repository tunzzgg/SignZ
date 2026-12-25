import SwiftUI
import NimbleViews

enum TabEnum: String, CaseIterable, Hashable {
    case sources
    case library
    case jailbreak
    case settings
    case certificates

    var title: String {
        switch self {
        case .sources: return .localized("Sources")
        case .library: return .localized("Library")
        case .jailbreak: return "App JB"
        case .settings: return .localized("Settings")
        case .certificates: return .localized("Certificates")
        }
    }

    var icon: String {
        switch self {
        case .sources: return "globe.desk"
        case .library: return "square.grid.2x2"
        case .jailbreak: return "hammer"
        case .settings: return "gearshape.2"
        case .certificates: return "person.text.rectangle"
        }
    }

    var selectedIcon: String {
        switch self {
        case .sources: return "globe.desk.fill"
        case .library: return "square.grid.2x2.fill"
        case .jailbreak: return "hammer.fill"
        case .settings: return "gearshape.2.fill"
        case .certificates: return "person.text.rectangle.fill"
        }
    }

    @ViewBuilder
    static func view(for tab: TabEnum) -> some View {
        switch tab {
        case .sources: SourcesView()
        case .library: LibraryView()
        case .jailbreak: JailbreakAppsView()
        case .settings: SettingsView()
        case .certificates:
            NBNavigationView(.localized("Certificates")) { CertificatesView() }
        }
    }

    static var defaultTabs: [TabEnum] {
        [.sources, .library, .jailbreak, .certificates, .settings]
    }

    static var customizableTabs: [TabEnum] {
        [.certificates]
    }
}
