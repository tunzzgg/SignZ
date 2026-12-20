//
//  SettingsView.swift
//  SignZ / Feather
//
//  Compact settings layout with reserved space for the floating right-side tab bar.
//

import SwiftUI
import NimbleViews
import UIKit
import Darwin
import IDeviceSwift

struct SettingsView: View {
    @AppStorage("feather.selectedCert") private var _storedSelectedCert: Int = 0
    @State private var _currentIcon: String? = UIApplication.shared.alternateIconName

    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [
            NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)
        ],
        animation: .snappy
    ) private var _certificates: FetchedResults<CertificatePair>

    // Keep the same certificate selection behavior as the original Feather view.
    private var selectedCertificate: CertificatePair? {
        guard _storedSelectedCert >= 0,
              _storedSelectedCert < _certificates.count else {
            return nil
        }
        return _certificates[_storedSelectedCert]
    }

    private let tabBarReservedWidth: CGFloat = 88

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
            // Reserve a strip on the right for SignZ's floating vertical tab bar.
            // This keeps rows, labels, and disclosure indicators from sitting underneath it.
            .safeAreaInset(edge: .trailing, spacing: 0) {
                Color.clear
                    .frame(width: tabBarReservedWidth)
                    .accessibilityHidden(true)
            }
            // Slightly smaller typography throughout Settings.
            .font(.system(size: 15))
            .tint(.accentColor)
        }
    }
}

// MARK: - Settings sections

private extension SettingsView {
    var aboutSection: some View {
        Section {
            NavigationLink(destination: AboutView()) {
                Label {
                    Text(verbatim: .localized(
                        "About %@",
                        arguments: Bundle.main.name
                    ))
                    .font(.system(size: 15, weight: .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
                } icon: {
                    FRAppIconView(size: 22)
                }
                .frame(minHeight: 40)
            }
        }
    }

    var appearanceSection: some View {
        Section {
            NavigationLink(destination: AppearanceView()) {
                settingsLabel("Appearance", systemImage: "paintbrush")
            }

            NavigationLink(destination: AppIconView(currentIcon: $_currentIcon)) {
                settingsLabel("App Icon", systemImage: "app.badge")
            }
        }
    }

    var udidSection: some View {
        Section {
            NavigationLink(destination: DeviceUDIDView()) {
                Label {
                    Text("UDID thiáº¿t bá»")
                        .font(.system(size: 15))
                } icon: {
                    Image(systemName: "iphone.gen3")
                        .font(.system(size: 17, weight: .regular))
                }
                .frame(minHeight: 40)
            }
        }
    }

    var certificatesSection: some View {
        NBSection(.localized("Certificates")) {
            if let certificate = selectedCertificate {
                CertificatesCellView(cert: certificate)
                    .font(.system(size: 14))
            } else {
                Text(.localized("No Certificate"))
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }

            NavigationLink(destination: CertificatesView()) {
                settingsLabel("Certificates", systemImage: "checkmark.seal")
            }
        } footer: {
            Text(.localized(
                "Add and manage certificates used for signing applications."
            ))
            .font(.system(size: 12))
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    var featuresSection: some View {
        NBSection(.localized("Features")) {
            NavigationLink(destination: ConfigurationView()) {
                settingsLabel("Signing Options", systemImage: "signature")
            }

            NavigationLink(destination: ArchiveView()) {
                settingsLabel("Archive & Compression", systemImage: "archivebox")
            }

            NavigationLink(destination: InstallationView()) {
                settingsLabel("Installation", systemImage: "arrow.down.circle")
            }
        } footer: {
            Text(.localized(
                "Configure the apps way of installing, its zip compression levels, and custom modifications to apps."
            ))
            .font(.system(size: 12))
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    var resetSection: some View {
        Section {
            NavigationLink(destination: ResetView()) {
                settingsLabel("Reset", systemImage: "trash")
                    .foregroundStyle(.primary)
            }
        } footer: {
            Text(.localized(
                "Reset the applications sources, certificates, apps, and general contents."
            ))
            .font(.system(size: 12))
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    func settingsLabel(
        _ title: String,
        systemImage: String
    ) -> some View {
        Label {
            Text(.localized(title))
                .font(.system(size: 15))
                .lineLimit(1)
                .minimumScaleFactor(0.88)
        } icon: {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .regular))
                .frame(width: 23)
        }
        .frame(minHeight: 40)
        .contentShape(Rectangle())
    }
}

// MARK: - Optional directory shortcuts
// Kept for compatibility with the existing project; this section is not shown by default.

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
                "All of the apps files are contained in the documents directory, here are some quick links to these."
            ))
            .font(.system(size: 12))
        }
    }
}
