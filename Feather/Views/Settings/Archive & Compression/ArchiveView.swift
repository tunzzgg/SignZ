//
//  ArchiveView.swift
//  Feather
//
//  Created by samara on 6.05.2025.
//

import SwiftUI
import Zip
import NimbleViews

// MARK: - View
struct ArchiveView: View {
	@AppStorage("Feather.compressionLevel") private var _compressionLevel: Int = ZipCompression.DefaultCompression.rawValue
	@AppStorage("Feather.useShareSheetForArchiving") private var _useShareSheet: Bool = false
	
	// MARK: Body
	var body: some View {
        SignZSettingsPageLayout {
            SignZSettingsHeading(title: "Lưu trữ & Nén")
            SignZSettingsCard {
                SignZSettingsMenu(
                    title: .localized("Compression Level"),
                    icon: "archivebox",
                    selection: $_compressionLevel,
                    values: ZipCompression.allCases.map(\.rawValue),
                    label: { raw in ZipCompression.allCases.first(where: { $0.rawValue == raw })?.label ?? String(raw) }
                )
                SignZSettingsDivider()
                SignZSettingsToggle(title: .localized("Show Sheet when Exporting"), icon: "square.and.arrow.up", isOn: $_useShareSheet)
                SignZSettingsNote(text: .localized("Toggling show sheet will present a share sheet after exporting to your files."))
            }
        }
    }
}
