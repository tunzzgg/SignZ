//
//  InstallationView.swift
//  Feather
//
//  Created by samara on 3.06.2025.
//

import SwiftUI
import NimbleViews

// MARK: - View
struct InstallationView: View {
	@AppStorage("Feather.installationMethod") private var _installationMethod: Int = 0
	@State private var _showMethodChangedAlert = false

	private let _installationMethods: [String] = [
		.localized("Server"),
		.localized("idevice")
	]
	
	// MARK: Body
	var body: some View {
        SignZSettingsPageLayout {
            SignZSettingsHeading(title: "Trình cài đặt")
            SignZSettingsCard {
                SignZSettingsMenu(title: "Kiểu cài đặt", icon: "arrow.down.app",
                    selection: $_installationMethod, values: Array(_installationMethods.indices),
                    label: { _installationMethods[$0] })
                SignZSettingsNote(text: "Máy chủ (Khuyến nghị): Sử dụng máy chủ cục bộ và itms-services:// để cài đặt ứng dụng.")
                SignZSettingsNote(text: "IDevice (nâng cao): Sử dụng VPN và tệp ghép nối, ghi vào AFC và gọi installd để theo dõi tiến trình cài đặt.")
            }
            if _installationMethod == 0 {
                ServerView()
            } else if _installationMethod == 1 {
                TunnelView()
            }
        }
		.onChange(of: _installationMethod) { newValue in
			guard newValue == 1 else { return }
			_showMethodChangedAlert = true
		}
		.alert(.localized("Advanced Installation Method"), isPresented: $_showMethodChangedAlert) {
			Button(.localized("Switch Back"), role: .destructive) {
				_installationMethod = 0
			}
			Button(.localized("OK"), role: .cancel) {}
		} message: {
			Text(.localized("idevice warning"))
		}


		.animation(.default, value: _installationMethod)
	}
}

