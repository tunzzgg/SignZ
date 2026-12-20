//
//  SettingsView.swift
//  SignZ / Feather
//
//  Compact, left-aligned Settings screen.
//  Keeps Feather's existing destinations and signing-related views intact.
//

import SwiftUI
import NimbleViews
import UIKit
import Darwin
import IDeviceSwift

struct SettingsView: View {
    @AppStorage("feather.selectedCert") private var storedSelectedCert: Int = 0
    @State private var currentIcon: String? = UIApplication.shared.alternateIconName

    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [
            NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)
        ],
        animation: .snappy
    ) private var certificates: FetchedResults<CertificatePair>

    // Space reserved for the floating tab bar on the right.
    // This only protects Settings content; resize the tab-bar view itself
    // in its own source file if the visible bar also needs to be smaller.
    private let trailingBarInset: CGFloat = 76

    private var selectedCertificate: CertificatePair? {
        guard certificates.indices.contains(storedSelectedCert) else {
            return nil
        }
        return certificates[storedSelectedCert]
    }

    var body: some View {
        NBNavigationView(.localized("Settings")) {
            Form {
                aboutSection
                appearanceSection
                udidSection
                certificatesSection
                featuresSection
                resetSection
            }
            .font(.system(size: 14))
            .listStyle(.insetGrouped)
            .scrollContentBackground(.visible)
            .environment(\.defaultMinListRowHeight, 40)
            .tint(.accentColor)
        }
        // Apply to the navigation container so pushed Settings pages also
        // keep clear of the floating tab bar.
        .safeAreaInset(edge: .trailing, spacing: 0) {
            Color.clear
                .frame(width: trailingBarInset)
                .accessibilityHidden(true)
        }
        .tint(.accentColor)
    }
}

// MARK: - Sections

private extension SettingsView {
    var aboutSection: some View {
        Section {
            NavigationLink(destination: AboutView()) {
                Label {
                    Text(verbatim: .localized(
                        "About %@",
                        arguments: Bundle.main.name
                    ))
                    .settingsPrimaryText()
                } icon: {
                    FRAppIconView(size: 20)
                        .frame(width: 24, height: 24)
                }
                .settingsRowContent()
            }
            .settingsRowInsets()
        }
    }

    var appearanceSection: some View {
        Section {
            NavigationLink(destination: AppearanceView()) {
                settingsRow("Appearance", symbol: "paintbrush")
            }
            .settingsRowInsets()

            NavigationLink(destination: AppIconView(currentIcon: $currentIcon)) {
                settingsRow("App Icon", symbol: "app.badge")
            }
            .settingsRowInsets()
        }
    }

    var udidSection: some View {
        Section {
            NavigationLink(destination: DeviceUDIDView()) {
                Label {
                    // Use explicit Unicode scalars so this label cannot become
                    // mojibake if the source file's encoding is changed.
                    Text(verbatim: "UDID thi\u{1EBF}t b\u{1ECB}")
                        .settingsPrimaryText()
                } icon: {
                    Image(systemName: "iphone.gen3")
                        .settingsSymbol()
                }
                .settingsRowContent()
            }
            .settingsRowInsets()
        }
    }

    var certificatesSection: some View {
        NBSection(.localized("Certificates")) {
            if let certificate = selectedCertificate {
                CertificatesCellView(cert: certificate)
                    .font(.system(size: 13))
                    .padding(.vertical, 2)
            } else {
                Text(.localized("No Certificate"))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 2)
            }

            NavigationLink(destination: CertificatesView()) {
                settingsRow("Certificates", symbol: "checkmark.seal")
            }
            .settingsRowInsets()
        } footer: {
            Text(.localized(
                "Add and manage certificates used for signing applications."
            ))
            .settingsFooterText()
        }
    }

    var featuresSection: some View {
        NBSection(.localized("Features")) {
            NavigationLink(destination: ConfigurationView()) {
                settingsRow("Signing Options", symbol: "signature")
            }
            .settingsRowInsets()

            NavigationLink(destination: ArchiveView()) {
                settingsRow("Archive & Compression", symbol: "archivebox")
            }
            .settingsRowInsets()

            NavigationLink(destination: InstallationView()) {
                settingsRow("Installation", symbol: "arrow.down.circle")
            }
            .settingsRowInsets()
        } footer: {
            Text(.localized(
                "Configure the installation method, ZIP compression level, and custom app modifications."
            ))
            .settingsFooterText()
        }
    }

    var resetSection: some View {
        Section {
            NavigationLink(destination: ResetView()) {
                settingsRow("Reset", symbol: "trash")
                    .foregroundStyle(.primary)
            }
            .settingsRowInsets()
        } footer: {
            Text(.localized(
                "Reset sources, certificates, signed apps, imported apps, and other app data."
            ))
            .settingsFooterText()
        }
    }

    func settingsRow(_ title: String, symbol: String) -> some View {
        Label {
            Text(.localized(title))
                .settingsPrimaryText()
        } icon: {
            Image(systemName: symbol)
                .settingsSymbol()
        }
        .settingsRowContent()
    }
}

// MARK: - Shared compact styling

private extension View {
    func settingsPrimaryText() -> some View {
        self
            .font(.system(size: 14, weight: .regular))
            .lineLimit(1)
            .minimumScaleFactor(0.82)
    }

    func settingsSymbol() -> some View {
        self
            .font(.system(size: 16, weight: .regular))
            .symbolRenderingMode(.hierarchical)
            .frame(width: 22)
            .foregroundStyle(Color.accentColor)
    }

    func settingsRowContent() -> some View {
        self
            .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
            .contentShape(Rectangle())
    }

    func settingsRowInsets() -> some View {
        self.listRowInsets(
            EdgeInsets(top: 2, leading: 12, bottom: 2, trailing: 8)
        )
    }

    func settingsFooterText() -> some View {
        self
            .font(.system(size: 11))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Optional directory shortcuts
// Kept for compatibility with the existing project; not shown in the UI.

extension SettingsView {
    @ViewBuilder
    func _directories() -> some View {
        NBSection(.localized("Misc")) {
            Button(.localized("Open Documents"), systemImage: "folder") {
                UIApplication.open(
                    URL.documentsDirectory.toSharedDocumentsURL()!
                )
            }

            Button(.localized("Open Archives"), systemImage: "folder") {
                UIApplication.open(
                    FileManager.default.archives.toSharedDocumentsURL()!
                )
            }

            Button(.localized("Open Certificates"), systemImage: "folder") {
                UIApplication.open(
                    FileManager.default.certificates.toSharedDocumentsURL()!
                )
            }
        } footer: {
            Text(.localized(
                "All app files are contained in the documents directory. These shortcuts open the related folders."
            ))
            .settingsFooterText()
        }
    }
}
