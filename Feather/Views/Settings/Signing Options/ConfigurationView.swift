//
//  SigningOptionsView.swift
//  Feather
//
//  Created by samara on 15.04.2025.
//

import SwiftUI
import NimbleViews

// MARK: - View
struct ConfigurationView: View {
	@StateObject private var _optionsManager = OptionsManager.shared
	@State var isRandomAlertPresenting = false
	@State var randomString = ""
	
	// MARK: Body
    private enum RulesPage: String, Identifiable {
        case names, identifiers
        var id: String { rawValue }
    }
    @State private var rulesPage: RulesPage?

    var body: some View {
        SignZSettingsPageLayout {
            SignZSettingsHeading(title: "Tùy chọn ký")
            SignZSettingsCard {
                SignZSettingsAction(title: .localized("Display Names"), icon: "character.cursor.ibeam") {
                    rulesPage = .names
                }
                SignZSettingsDivider()
                SignZSettingsAction(title: .localized("Identifiers"), icon: "person.text.rectangle") {
                    rulesPage = .identifiers
                }
                SignZSettingsNote(text: .localized("This allows you to set rules for automatically replacing the Bundle ID/Display Name when signing an app."))
            }
            SignZSettingsCard {
                Menu {
                    Button(.localized("Change")) {
                        randomString = _optionsManager.options.ppqString
                        isRandomAlertPresenting = true
                    }
                    Button(.localized("Copy")) {
                        UIPasteboard.general.string = _optionsManager.options.ppqString
                    }
                } label: {
                    SignZSettingsLabel(title: .localized("PPQ Protection"), icon: "character.textbox")
                }
            }
            SignZSigningSettingsCards(options: $_optionsManager.options)
        }
        .sheet(item: $rulesPage) { page in
            NBNavigationView("", displayMode: .inline) {
                if page == .names {
                    ConfigurationDictView(title: .localized("Display Names"), dataDict: $_optionsManager.options.displayNames)
                } else {
                    ConfigurationDictView(title: .localized("Identifiers"), dataDict: $_optionsManager.options.identifiers)
                }
            }
        }
        .alert(_optionsManager.options.ppqString, isPresented: $isRandomAlertPresenting) {
            _randomMenuAlert()
        }
        .onChange(of: _optionsManager.options) { _ in
            _optionsManager.saveOptions()
        }
    }
}

// MARK: - Extension: View
extension ConfigurationView {
	@ViewBuilder
	private func _randomMenuItem() -> some View {
		Section(_optionsManager.options.ppqString) {
			Button(.localized("Change")) {
				isRandomAlertPresenting = true
			}
			Button(.localized("Copy")) {
				UIPasteboard.general.string = _optionsManager.options.ppqString
			}
		}
	}
	
	@ViewBuilder
	private func _randomMenuAlert() -> some View {
		TextField(.localized("String"), text: $randomString)
		Button(.localized("Save")) {
			if !randomString.isEmpty {
				_optionsManager.options.ppqString = randomString
			}
		}
		
		Button(.localized("Cancel"), role: .cancel) {}
	}
}
