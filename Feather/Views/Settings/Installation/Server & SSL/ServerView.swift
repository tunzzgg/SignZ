//
//  ServerView.swift
//  Feather
//
//  Created by samara on 6.05.2025.
//

import SwiftUI
import NimbleJSON
import NimbleViews

// MARK: - Extension: Model
extension ServerView {
	struct ServerPackModel: Decodable {
		var cert: String
		var ca: String
		var key: String
		var info: ServerPackInfo
		
		private enum CodingKeys: String, CodingKey {
			case cert, ca, key1, key2, info
		}
		
		init(from decoder: Decoder) throws {
			let container = try decoder.container(keyedBy: CodingKeys.self)
			cert = try container.decode(String.self, forKey: .cert)
			ca = try container.decode(String.self, forKey: .ca)
			let key1 = try container.decode(String.self, forKey: .key1)
			let key2 = try container.decode(String.self, forKey: .key2)
			key = key1 + key2
			info = try container.decode(ServerPackInfo.self, forKey: .info)
		}
		
		struct ServerPackInfo: Decodable {
			var issuer: Domains
			var domains: Domains
		}
		
		struct Domains: Decodable {
			var commonName: String
			
			private enum CodingKeys: String, CodingKey {
				case commonName = "commonName"
			}
		}
	}
}

// MARK: - View
struct ServerView: View {
	@AppStorage("Feather.ipFix") private var _ipFix: Bool = false
	@AppStorage("Feather.serverMethod") private var _serverMethod: Int = 0
	private let _serverMethods: [String] = [.localized("Fully Local"), .localized("Semi Local")]
	
	private let _dataService = NBFetchService()
	private let _serverPackUrl = "https://backloop.dev/pack.json"
	
	// MARK: Body
	var body: some View {
        Group {
        SignZSettingsCard {
            SignZSettingsMenu(title: "Loại máy chủ", icon: "server.rack",
                selection: $_serverMethod, values: Array(_serverMethods.indices),
                label: { _serverMethods[$0] })
            SignZSettingsToggle(title: "Chỉ sử dụng địa chỉ localhost", icon: "lifepreserver", isOn: $_ipFix)
                .disabled(_serverMethod != 1)
        }
        SignZSettingsCard {
            SignZSettingsAction(title: "Cập nhật chứng chỉ SSL", icon: "arrow.down.doc") {
                FR.downloadSSLCertificates(from: _serverPackUrl) { success in
                    DispatchQueue.main.async {
                        UIAlertController.showAlertWithOk(
                            title: .localized("SSL Certificates"),
                            message: success ? .localized("Certificates updated successfully.") : .localized("Failed to download, check your internet connection and try again.")
                        )
                    }
                }
            }
        }
        }
	}
}
