//
//  SettingsView.swift
//  SignZ / Feather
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
        sortDescriptors: [NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)],
        animation: .snappy
    ) private var _certificates: FetchedResults<CertificatePair>

    private var selectedCertificate: CertificatePair? {
        guard _storedSelectedCert >= 0, _storedSelectedCert < _certificates.count else {
            return nil
        }
        return _certificates[_storedSelectedCert]
    }

    private let _donationsUrl = "https://github.com/sponsors/claration"
    private let _githubUrl = "https://github.com/claration/Feather"

    var body: some View {
        NBNavigationView(.localized("Settings")) {
            Form {
                _feedback()

                Section {
                    NavigationLink(destination: AppearanceView()) {
                        _settingsLabel("Appearance", icon: "paintbrush")
                    }
                    NavigationLink(destination: AppIconView(currentIcon: $_currentIcon)) {
                        _settingsLabel("App Icon", icon: "app.badge")
                    }
                }

                Section {
                    NavigationLink(destination: DeviceUDIDView()) {
                        Label {
                            Text("UDID thi\u{1EBF}t b\u{1ECB}")
                                .font(.system(size: 14))
                        } icon: {
                            Image(systemName: "iphone.gen3")
                                .font(.system(size: 16))
                                .frame(width: 22)
                        }
                    }
                }

                NBSection(.localized("Certificates")) {
                    if let cert = selectedCertificate {
                        CertificatesCellView(cert: cert)
                            .font(.system(size: 13))
                    } else {
                        Text(.localized("No Certificate"))
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    NavigationLink(destination: CertificatesView()) {
                        _settingsLabel("Certificates", icon: "checkmark.seal")
                    }
                } footer: {
                    Text(.localized("Add and manage certificates used for signing applications."))
                        .font(.system(size: 11))
                }

                NBSection(.localized("Features")) {
                    NavigationLink(destination: ConfigurationView()) {
                        _settingsLabel("Signing Options", icon: "signature")
                    }
                    NavigationLink(destination: ArchiveView()) {
                        _settingsLabel("Archive & Compression", icon: "archivebox")
                    }
                    NavigationLink(destination: InstallationView()) {
                        _settingsLabel("Installation", icon: "arrow.down.circle")
                    }
                } footer: {
                    Text(.localized("Configure the apps way of installing, its zip compression levels, and custom modifications to apps."))
                        .font(.system(size: 11))
                }

                Section {
                    NavigationLink(destination: ResetView()) {
                        _settingsLabel("Reset", icon: "trash")
                    }
                } footer: {
                    Text(.localized("Reset the applications sources, certificates, apps, and general contents."))
                        .font(.system(size: 11))
                }
            }
            .font(.system(size: 14))
            .listStyle(.insetGrouped)
            .tint(.accentColor)
        }
    }

    @ViewBuilder
    private func _settingsLabel(_ title: String, icon: String) -> some View {
        Label {
            Text(.localized(title))
                .font(.system(size: 14))
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        } icon: {
            Image(systemName: icon)
                .font(.system(size: 16))
                .frame(width: 22)
        }
        .frame(minHeight: 36, alignment: .leading)
    }
}

extension SettingsView {
    @ViewBuilder
    private func _feedback() -> some View {
        Section {
            NavigationLink(destination: AboutView()) {
                Label {
                    Text(verbatim: .localized("About %@", arguments: Bundle.main.name))
                        .font(.system(size: 14))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                } icon: {
                    FRAppIconView(size: 21)
                        .frame(width: 24, height: 24)
                }
                .frame(minHeight: 36, alignment: .leading)
            }
        }
    }

    @ViewBuilder
    private func _directories() -> some View {
        NBSection(.localized("Misc")) {
            Button(.localized("Open Documents"), systemImage: "folder") {
                UIApplication.open(URL.documentsDirectory.toSharedDocumentsURL()!)
            }
            Button(.localized("Open Archives"), systemImage: "folder") {
                UIApplication.open(FileManager.default.archives.toSharedDocumentsURL()!)
            }
            Button(.localized("Open Certificates"), systemImage: "folder") {
                UIApplication.open(FileManager.default.certificates.toSharedDocumentsURL()!)
            }
        } footer: {
            Text(.localized("All of the apps files are contained in the documents directory, here are some quick links to these."))
                .font(.system(size: 11))
        }
    }
}
