//
//  SettingsView.swift
//  SignZ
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
                }

                Section {
                    NavigationLink(destination: DeviceUDIDView()) {
                        _settingsLabel("UDID Thiết Bị", icon: "iphone.gen3")
                    }
                }

                NBSection(.localized("Certificates")) {
                    if let cert = selectedCertificate {
                        CertificatesCellView(cert: cert)
                            .font(.system(size: 12))
                            .padding(.vertical, 1)
                    } else {
                        Text(.localized("No Certificate"))
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .padding(.vertical, 1)
                    }

                    NavigationLink(destination: CertificatesView()) {
                        _settingsLabel("Certificates", icon: "checkmark.seal")
                    }
                } footer: {
                    Text(.localized("Add and manage certificates used for signing applications."))
                        .font(.system(size: 11))
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(.secondary)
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
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(.secondary)
                }

                Section {
                    NavigationLink(destination: ResetView()) {
                        _settingsLabel("Reset", icon: "trash")
                    }
                } footer: {
                    Text(.localized("Reset the applications sources, certificates, apps, and general contents."))
                        .font(.system(size: 11))
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(.secondary)
                }
            }
            .font(.system(size: 13))
            .listStyle(.insetGrouped)
            .modifier(SignZTransparentScrollBackground())
            .environment(\.defaultMinListRowHeight, 35)
            .modifier(SignZCompactSectionSpacing())
            .listRowInsets(EdgeInsets(top: 3, leading: 10, bottom: 3, trailing: 10))
            .listRowBackground(SignZSettingsGlassRowBackground())
            .listRowSeparator(.hidden)
            .scrollIndicators(.hidden)
            .background(SignZSettingsGlassBackdrop())
            .tint(.accentColor)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(SignZSettingsGlassBackdrop())
    }

    @ViewBuilder
    private func _settingsLabel(_ title: String, icon: String) -> some View {
        Label {
            Text(.localized(title))
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        } icon: {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .frame(width: 22)
                .foregroundStyle(Color.accentColor)
        }
        .frame(minHeight: 35, alignment: .leading)
        .padding(.vertical, 0)
        .contentShape(Rectangle())
    }
}

extension SettingsView {
    @ViewBuilder
    private func _feedback() -> some View {
        Section {
            NavigationLink(destination: AboutView()) {
                Label {
                    Text("Giới Thiệu SignZ")
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                } icon: {
                    FRAppIconView(size: 16)
                        .frame(width: 22, height: 22)
                }
                .frame(minHeight: 35, alignment: .leading)
                .contentShape(Rectangle())
            }
        }
    }

    @ViewBuilder
    private func _directories() -> some View {
        NBSection(.localized("Misc")) {
            Button(.localized("Open Documents"), systemImage: "folder") {
                UIApplication.open(URL.documentsDirectory.toSharedDocumentsURL()!)
            }
            .buttonStyle(SignZSettingsGlassButtonStyle())

            Button(.localized("Open Archives"), systemImage: "folder") {
                UIApplication.open(FileManager.default.archives.toSharedDocumentsURL()!)
            }
            .buttonStyle(SignZSettingsGlassButtonStyle())

            Button(.localized("Open Certificates"), systemImage: "folder") {
                UIApplication.open(FileManager.default.certificates.toSharedDocumentsURL()!)
            }
            .buttonStyle(SignZSettingsGlassButtonStyle())
        } footer: {
            Text(.localized("All of the apps files are contained in the documents directory, here are some quick links to these."))
                .font(.system(size: 11))
        }
    }
}

/// Reduces the oversized gaps between grouped Settings sections on newer iOS.
private struct SignZCompactSectionSpacing: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.listSectionSpacing(8)
        } else {
            content
        }
    }
}

/// Hides the default opaque Form/List canvas on iOS 16+.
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
