//
//  DeviceUDIDView.swift
//  SignZ
//
//  UDID acquisition is completed in Safari using Apple's Profile Service flow.
//  The user then pastes the displayed UDID here. SignZ stores it in Keychain.
//

import SwiftUI
import UIKit
import Security

private enum SignZUDIDKeychain {
    private static let service = "com.signz.device-identity"
    private static let account = "hardware-udid"

    static func load() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        return value
    }

    @discardableResult
    static func save(_ value: String) -> OSStatus {
        guard let data = value.data(using: .utf8) else { return errSecParam }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if updateStatus == errSecSuccess {
            return errSecSuccess
        }
        if updateStatus != errSecItemNotFound {
            return updateStatus
        }

        var addQuery = query
        attributes.forEach { addQuery[$0.key] = $0.value }
        return SecItemAdd(addQuery as CFDictionary, nil)
    }

    @discardableResult
    static func delete() -> OSStatus {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecItemNotFound ? errSecSuccess : status
    }
}

struct DeviceUDIDView: View {
    @State private var enteredUDID = ""
    @State private var savedUDID: String?
    @State private var statusMessage: String?
    @State private var showingDeleteConfirmation = false

    private let serviceURL = URL(string: "https://udid.tech/download-profile")!

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Lấy UDID iPhone", systemImage: "iphone.gen3")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text("Mở trang lấy UDID bằng Safari. Sau khi trang hiển thị mã UDID, sao chép mã rồi quay lại đây để lưu vào SignZ.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)

                Link(destination: serviceURL) {
                    Label("Mở trang lấy UDID bằng Safari", systemImage: "safari")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            } header: {
                Text("Bước 1 · Lấy UDID")
            }

            Section {
                HStack(spacing: 8) {
                    TextField("Dán UDID (24 hoặc 40 ký tự hex)", text: $enteredUDID)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .font(.system(.body, design: .monospaced))
                        .textContentType(.none)

                    Button {
                        if let clipboard = UIPasteboard.general.string {
                            enteredUDID = clipboard.trimmingCharacters(in: .whitespacesAndNewlines)
                        }
                    } label: {
                        Image(systemName: "doc.on.clipboard")
                    }
                    .accessibilityLabel("Dán từ bộ nhớ tạm")
                }

                Button {
                    saveUDID()
                } label: {
                    Label("Lưu UDID vào SignZ", systemImage: "lock.shield")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .disabled(!isValidUDID(enteredUDID))
            } header: {
                Text("Bước 2 · Lưu trong ứng dụng")
            } footer: {
                Text("SignZ hỗ trợ UDID 24 ký tự (dạng 8-16) và UDID 40 ký tự hex.")
            }

            Section("UDID đã lưu") {
                if let savedUDID {
                    Text(savedUDID)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                        .foregroundStyle(.primary)

                    Button {
                        UIPasteboard.general.string = savedUDID
                        statusMessage = "Đã sao chép UDID."
                    } label: {
                        Label("Sao chép UDID", systemImage: "doc.on.doc")
                    }

                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Label("Xóa UDID đã lưu", systemImage: "trash")
                    }
                } else {
                    Label("Chưa lưu UDID", systemImage: "info.circle")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Label("Bảo mật và quyền riêng tư", systemImage: "hand.raised")
                    .font(.headline)

                Text("UDID được lưu cục bộ trong iOS Keychain của ứng dụng SignZ, không tự động gửi đến máy chủ SignZ. Việc lấy mã qua trang UDID.tech là dịch vụ bên thứ ba; hãy đọc chính sách của họ và chỉ cài hồ sơ cấu hình nếu bạn tin tưởng. Gỡ ứng dụng có thể làm mất dữ liệu Keychain tùy theo cấu hình và trạng thái hệ thống.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Link("Chính sách UDID.tech", destination: URL(string: "https://udid.tech/privacy-policy")!)
            }

            if let statusMessage {
                Section {
                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("UDID thiết bị")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: reloadSavedUDID)
        .confirmationDialog(
            "Xóa UDID đã lưu khỏi SignZ?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Xóa UDID", role: .destructive, action: deleteUDID)
            Button("Hủy", role: .cancel) {}
        } message: {
            Text("Thao tác này chỉ xóa bản UDID được lưu trong Keychain của SignZ.")
        }
    }

    /// Accepts modern 24-hex UDIDs (often displayed as 8-16)
    /// and legacy 40-hex UDIDs.
    private func normalizedUDID(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let compact = trimmed.replacingOccurrences(of: "-", with: "")

        guard isHex(compact) else { return trimmed }

        if compact.count == 24 {
            let split = compact.index(compact.startIndex, offsetBy: 8)
            return String(compact[..<split]) + "-" + String(compact[split...])
        }

        if compact.count == 40 {
            return compact
        }

        return trimmed
    }

    private func isHex(_ value: String) -> Bool {
        value.unicodeScalars.allSatisfy {
            (48...57).contains($0.value) || (65...70).contains($0.value)
        }
    }

    private func isValidUDID(_ value: String) -> Bool {
        let compact = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .replacingOccurrences(of: "-", with: "")

        return (compact.count == 24 || compact.count == 40) && isHex(compact)
    }

    private func reloadSavedUDID() {
        savedUDID = SignZUDIDKeychain.load()
    }

    private func saveUDID() {
        let value = normalizedUDID(enteredUDID)
        guard isValidUDID(value) else {
            statusMessage = "UDID không đúng định dạng. Hãy kiểm tra lại mã 40 ký tự."
            return
        }

        let status = SignZUDIDKeychain.save(value)
        if status == errSecSuccess {
            savedUDID = value
            enteredUDID = ""
            statusMessage = "Đã lưu UDID an toàn trong Keychain."
        } else {
            statusMessage = "Không thể lưu UDID. Lỗi Keychain: \(status)."
        }
    }

    private func deleteUDID() {
        let status = SignZUDIDKeychain.delete()
        if status == errSecSuccess {
            savedUDID = nil
            enteredUDID = ""
            statusMessage = "Đã xóa UDID khỏi SignZ."
        } else {
            statusMessage = "Không thể xóa UDID. Lỗi Keychain: \(status)."
        }
    }
}
