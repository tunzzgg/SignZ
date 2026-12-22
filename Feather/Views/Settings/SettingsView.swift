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
                    NavigationLink(destination: WallpaperSettingsView()) {
                        _settingsLabel("Ảnh nền", icon: "photo.on.rectangle.angled")
                    }
                }

                Section {
                    NavigationLink(destination: DeviceUDIDView()) {
                        _settingsLabel("UDID thiết bị", icon: "iphone.gen3")
                    }
                }

                NBSection(.localized("Certificates")) {
                    if let cert = selectedCertificate {
                        CertificatesCellView(cert: cert)
                            .font(.system(size: 11))
                            .padding(.vertical, 1)
                    } else {
                        Text(.localized("No Certificate"))
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }

                    NavigationLink(destination: CertificatesView()) {
                        _settingsLabel("Certificates", icon: "checkmark.seal")
                    }
                } footer: {
                    Text(.localized("Add and manage certificates used for signing applications."))
                        .font(.system(size: 10))
                        .fixedSize(horizontal: false, vertical: true)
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
                        .font(.system(size: 10))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Section {
                    NavigationLink(destination: ResetView()) {
                        _settingsLabel("Reset", icon: "trash")
                    }
                } footer: {
                    Text(.localized("Reset the applications sources, certificates, apps, and general contents."))
                        .font(.system(size: 10))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .font(.system(size: 12))
            .listStyle(.insetGrouped)
            // Make the Form itself transparent so the app-wide wallpaper can show through.
            .modifier(SignZTransparentScrollBackground())
            // Render grouped rows as glass instead of opaque white cards.
            .listRowBackground(Rectangle().fill(Material.ultraThin))
            .background(Color.clear)
            .tint(.accentColor)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.clear)
    }

    @ViewBuilder
    private func _settingsLabel(_ title: String, icon: String) -> some View {
        Label {
            Text(.localized(title))
                .font(.system(size: 12, weight: .regular))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        } icon: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .regular))
                .frame(width: 19)
        }
        .frame(minHeight: 29, alignment: .leading)
        .padding(.vertical, 0)
    }
}

extension SettingsView {
    @ViewBuilder
    private func _feedback() -> some View {
        Section {
            NavigationLink(destination: AboutView()) {
                Label {
                    Text("Giới Thiệu SignZ")
                        .font(.system(size: 12))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                } icon: {
                    FRAppIconView(size: 18)
                        .frame(width: 20, height: 20)
                }
                .frame(minHeight: 29, alignment: .leading)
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
                .font(.system(size: 10))
        }
    }
}

/// Hides the default opaque Form/List canvas on iOS 16+ while remaining
/// compatible with older deployment targets.
private struct SignZTransparentScrollBackground: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.scrollContentBackground(.hidden)
        } else {
            content
        }
    }
}
