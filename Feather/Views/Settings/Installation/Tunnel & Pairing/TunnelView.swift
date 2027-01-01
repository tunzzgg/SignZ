//
//  SettingsTunnelView.swift
//  Feather (idevice)
//
//  Created by samara on 29.04.2025.
//

import SwiftUI
import NimbleViews
import IDeviceSwift

// MARK: - View
struct TunnelView: View {
	@State private var _isImportingPairingPresenting = false
	
	@State var doesHavePairingFile = false
	@State private var isLocalDevVpnAvailable = false
	
	// MARK: Body
	var body: some View {
        Group {
        SignZSettingsCard {
            SignZSettingsHeading(title: "Ghép nối")
            if #available(iOS 17.4, *) {
            } else {
                _tunnelInfo()
                TunnelHeaderView()
            }
            SignZSettingsNote(text: doesHavePairingFile
                ? .localized("Seems like you've gotten your hands on your pairing file!")
                : .localized("No pairing file found, please import it."))
            SignZSettingsAction(title: .localized("Import Pairing File"), icon: "square.and.arrow.down") {
                _isImportingPairingPresenting = true
            }
            if #available(iOS 17.4, *) {
            } else {
                SignZSettingsAction(title: .localized("Restart Heartbeat"), icon: "arrow.counterclockwise") {
                    HeartbeatManager.shared.start(true)
                    DispatchQueue.global(qos: .userInitiated).async {
                        if !HeartbeatManager.shared.checkSocketConnection().isConnected {
                            DispatchQueue.main.async {
                                UIAlertController.showAlertWithOk(
                                    title: "Socket",
                                    message: "Unable to connect to TCP. Make sure you have loopback VPN enabled and you are on WiFi or Airplane mode."
                                )
                            }
                        }
                    }
                }
            }
        }
        SignZSettingsCard {
            SignZSettingsHeading(title: .localized("Help"))
            SignZSettingsAction(title: .localized("Pairing File Guide"), icon: "questionmark.circle") {
                UIApplication.open("https://github.com/claration/Impactor#pairing-file")
            }
            if isLocalDevVpnAvailable {
                SignZSettingsAction(title: .localized("Connect to LocalDevVPN"), icon: "link") {
                    UIApplication.open("localdevvpn://enable?scheme=feather")
                }
            } else {
                SignZSettingsAction(title: .localized("Download LocalDevVPN"), icon: "arrow.down.app") {
                    UIApplication.open("https://apps.apple.com/us/app/localdevvpn/id6755608044")
                }
            }
        }
        }
		.sheet(isPresented: $_isImportingPairingPresenting) {
			FileImporterRepresentableView(
				allowedContentTypes:  [.xmlPropertyList, .plist, .mobiledevicepairing],
				onDocumentsPicked: { urls in
					guard let selectedFileURL = urls.first else { return }
					FR.movePairing(selectedFileURL)
					doesHavePairingFile = true
				}
			)
			.ignoresSafeArea()
		}
		.onAppear {
			doesHavePairingFile = FileManager.default.fileExists(atPath: HeartbeatManager.pairingFile())
				? true
				: false
			if let url = URL(string: "localdevvpn://") {
				isLocalDevVpnAvailable = UIApplication.shared.canOpenURL(url)
			} else {
				isLocalDevVpnAvailable = false
			}
		}
	}
	
	@ViewBuilder
	private func _tunnelInfo() -> some View {
		HStack {
			VStack(alignment: .leading, spacing: 6) {
				Text(.localized("Heartbeat"))
					.font(.headline)
				Text(.localized("The heartbeat is activated in the background, it will restart when the app is re-opened or prompted. If the status below is pulsing, that means its healthy."))
					.font(.subheadline)
					.foregroundStyle(.secondary)
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
		}
	}
}
