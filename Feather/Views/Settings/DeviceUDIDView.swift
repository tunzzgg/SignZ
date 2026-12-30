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

struct SignZCertificateRecord: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var udid: String
    var purchaseDate: Date
    var expirationDate: Date

    init(
        id: UUID = UUID(),
        name: String,
        udid: String,
        purchaseDate: Date,
        expirationDate: Date
    ) {
        self.id = id
        self.name = name
        self.udid = udid
        self.purchaseDate = purchaseDate
        self.expirationDate = expirationDate
    }

    var daysRemaining: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let expiry = calendar.startOfDay(for: expirationDate)
        return calendar.dateComponents([.day], from: today, to: expiry).day ?? 0
    }

    var isExpired: Bool { daysRemaining < 0 }
}

private enum SignZCertificateStore {
    private static let storageKey = "com.signz.offline-purchased-certificates.v1"

    static func load() -> [SignZCertificateRecord] {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let records = try? JSONDecoder().decode([SignZCertificateRecord].self, from: data) else {
            return []
        }
        return records
    }

    static func save(_ records: [SignZCertificateRecord]) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

struct DeviceUDIDView: View {
    @State private var enteredUDID = ""
    @State private var savedUDID: String?
    @State private var statusMessage: String?
    @State private var showingDeleteConfirmation = false

    @State private var certificates: [SignZCertificateRecord] = []
    @State private var showingCertificateEditor = false
    @State private var certificateToEdit: SignZCertificateRecord?

    private let serviceURL = URL(string: "https://udid.tech/download-profile")!

    private var activeCertificateCount: Int {
        certificates.filter { !$0.isExpired }.count
    }

    private var expiringCertificateCount: Int {
        certificates.filter { !$0.isExpired && $0.daysRemaining <= 30 }.count
    }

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

                Button(action: saveUDID) {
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
                HStack {
                    Label("Chứng chỉ đã mua", systemImage: "checkmark.seal")
                        .font(.headline)
                    Spacer()
                    Text("\(certificates.count)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    certificateSummary(value: activeCertificateCount, title: "Còn hạn", color: .green)
                    certificateSummary(value: expiringCertificateCount, title: "Sắp hết hạn", color: .orange)
                    certificateSummary(
                        value: certificates.filter { $0.isExpired }.count,
                        title: "Hết hạn",
                        color: .red
                    )
                }
                .padding(.vertical, 4)

                if certificates.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 27))
                            .foregroundStyle(.secondary)
                        Text("Chưa có chứng chỉ")
                            .font(.subheadline.weight(.medium))
                        Text("Thêm thông tin chứng chỉ đã mua để SignZ theo dõi ngày hết hạn offline.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                } else {
                    ForEach(certificates) { certificate in
                        certificateRow(certificate)
                    }
                }

                Button {
                    certificateToEdit = nil
                    showingCertificateEditor = true
                } label: {
                    Label("Thêm chứng chỉ đã mua", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            } header: {
                Text("Quản lý hạn chứng chỉ")
            } footer: {
                Text("Thông tin chứng chỉ được nhập và lưu cục bộ trên thiết bị. SignZ tự tính số ngày còn lại dựa trên ngày hết hạn bạn cung cấp.")
            }

            Section {
                Label("Bảo mật và quyền riêng tư", systemImage: "hand.raised")
                    .font(.headline)

                Text("UDID được lưu cục bộ trong iOS Keychain của ứng dụng SignZ. Danh sách chứng chỉ và ngày hết hạn được lưu cục bộ bằng bộ nhớ ứng dụng. SignZ không tự động gửi các dữ liệu này đến máy chủ.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Text("Lưu ý: thông tin ngày hết hạn do bạn nhập chỉ là lịch theo dõi cá nhân. Ứng dụng không thể xác minh chứng chỉ còn được nhà cung cấp ký, còn hiệu lực trên máy chủ Apple, hoặc UDID đã thực sự được đăng ký chỉ bằng cách lưu mã và ngày tháng.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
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
        .onAppear {
            reloadSavedUDID()
            certificates = SignZCertificateStore.load()
        }
        .sheet(isPresented: $showingCertificateEditor) {
            SignZCertificateEditorView(
                certificate: certificateToEdit,
                defaultUDID: savedUDID ?? "",
                onSave: saveCertificate
            )
        }
        .confirmationDialog(
            "Xóa UDID đã lưu khỏi SignZ?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Xóa UDID", role: .destructive, action: deleteUDID)
            Button("Hủy", role: .cancel) {}
        } message: {
            Text("Thao tác này chỉ xóa bản UDID được lưu trong Keychain của SignZ. Các bản ghi chứng chỉ sẽ không bị xóa.")
        }
    }

    @ViewBuilder
    private func certificateRow(_ certificate: SignZCertificateRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(certificate.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)

                    Text(certificate.isExpired
                         ? "Đã hết hạn"
                         : "Còn \(certificate.daysRemaining) ngày")
                        .font(.caption)
                        .foregroundStyle(certificateStatusColor(certificate))
                }

                Spacer()

                Text(certificate.isExpired ? "Hết hạn" : (certificate.daysRemaining <= 30 ? "Sắp hết hạn" : "Còn hạn"))
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(certificateStatusColor(certificate).opacity(0.12))
                    .foregroundStyle(certificateStatusColor(certificate))
                    .clipShape(Capsule())
            }

            Text("Hết hạn: \(formattedDate(certificate.expirationDate))")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 5) {
                Image(systemName: udidMatchesSaved(certificate.udid) ? "checkmark.circle.fill" : "exclamationmark.circle")
                Text(udidMatchesSaved(certificate.udid) ? "UDID trùng với UDID đang lưu" : "UDID khác hoặc chưa lưu")
            }
            .font(.caption2)
            .foregroundStyle(udidMatchesSaved(certificate.udid) ? .green : .orange)

            HStack {
                Button {
                    certificateToEdit = certificate
                    showingCertificateEditor = true
                } label: {
                    Label("Sửa", systemImage: "pencil")
                        .font(.caption)
                }

                Spacer()

                Button(role: .destructive) {
                    deleteCertificate(certificate)
                } label: {
                    Label("Xóa", systemImage: "trash")
                        .font(.caption)
                }
            }
        }
        .padding(.vertical, 5)
    }

    private func certificateSummary(value: Int, title: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text("\(value)")
                .font(.title3.weight(.semibold))
                .foregroundStyle(color)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func certificateStatusColor(_ certificate: SignZCertificateRecord) -> Color {
        if certificate.isExpired { return .red }
        if certificate.daysRemaining <= 30 { return .orange }
        return .green
    }

    private func udidMatchesSaved(_ certificateUDID: String) -> Bool {
        guard let savedUDID else { return false }
        return compactUDID(certificateUDID) == compactUDID(savedUDID)
    }

    private func compactUDID(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .replacingOccurrences(of: "-", with: "")
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    private func saveCertificate(_ certificate: SignZCertificateRecord) {
        if let index = certificates.firstIndex(where: { $0.id == certificate.id }) {
            certificates[index] = certificate
        } else {
            certificates.append(certificate)
        }
        certificates.sort { $0.expirationDate < $1.expirationDate }
        SignZCertificateStore.save(certificates)
        statusMessage = "Đã lưu thông tin chứng chỉ trên thiết bị."
    }

    private func deleteCertificate(_ certificate: SignZCertificateRecord) {
        certificates.removeAll { $0.id == certificate.id }
        SignZCertificateStore.save(certificates)
        statusMessage = "Đã xóa bản ghi chứng chỉ."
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
            statusMessage = "UDID không đúng định dạng. Hãy kiểm tra lại mã."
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

private struct SignZCertificateEditorView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var udid: String
    @State private var purchaseDate: Date
    @State private var expirationDate: Date

    private let existingID: UUID?
    private let onSave: (SignZCertificateRecord) -> Void

    init(
        certificate: SignZCertificateRecord?,
        defaultUDID: String,
        onSave: @escaping (SignZCertificateRecord) -> Void
    ) {
        _name = State(initialValue: certificate?.name ?? "")
        _udid = State(initialValue: certificate?.udid ?? defaultUDID)
        _purchaseDate = State(initialValue: certificate?.purchaseDate ?? Date())
        _expirationDate = State(initialValue: certificate?.expirationDate ?? Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date())
        existingID = certificate?.id
        self.onSave = onSave
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Thông tin chứng chỉ") {
                    TextField("Tên chứng chỉ", text: $name)
                    TextField("UDID được đăng ký", text: $udid)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .font(.system(.footnote, design: .monospaced))
                }

                Section("Thời hạn") {
                    DatePicker("Ngày mua", selection: $purchaseDate, displayedComponents: .date)
                    DatePicker("Ngày hết hạn", selection: $expirationDate, in: purchaseDate..., displayedComponents: .date)
                }

                Section {
                    Text("Đây là dữ liệu theo dõi do bạn tự nhập. SignZ không xác minh trạng thái chứng chỉ với Apple hoặc nhà cung cấp.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(existingID == nil ? "Thêm chứng chỉ" : "Sửa chứng chỉ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        let record = SignZCertificateRecord(
                            id: existingID ?? UUID(),
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            udid: udid.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                            purchaseDate: purchaseDate,
                            expirationDate: expirationDate
                        )
                        onSave(record)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                              udid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                              expirationDate < purchaseDate)
                }
            }
        }
    }
}
