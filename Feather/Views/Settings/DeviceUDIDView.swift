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
                    Label("Láº¥y UDID iPhone", systemImage: "iphone.gen3")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text("Má» trang láº¥y UDID báº±ng Safari. Sau khi trang hiá»n thá» mÃ£ UDID, sao chÃ©p mÃ£ rá»i quay láº¡i ÄÃ¢y Äá» lÆ°u vÃ o SignZ.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)

                Link(destination: serviceURL) {
                    Label("Má» trang láº¥y UDID báº±ng Safari", systemImage: "safari")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            } header: {
                Text("BÆ°á»c 1 Â· Láº¥y UDID")
            }

            Section {
                HStack(spacing: 8) {
                    TextField("DÃ¡n UDID (24 hoáº·c 40 kÃ½ tá»± hex)", text: $enteredUDID)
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
                    .accessibilityLabel("DÃ¡n tá»« bá» nhá» táº¡m")
                }

                Button(action: saveUDID) {
                    Label("LÆ°u UDID vÃ o SignZ", systemImage: "lock.shield")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .disabled(!isValidUDID(enteredUDID))
            } header: {
                Text("BÆ°á»c 2 Â· LÆ°u trong á»©ng dá»¥ng")
            } footer: {
                Text("SignZ há» trá»£ UDID 24 kÃ½ tá»± (dáº¡ng 8-16) vÃ  UDID 40 kÃ½ tá»± hex.")
            }

            Section("UDID ÄÃ£ lÆ°u") {
                if let savedUDID {
                    Text(savedUDID)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                        .foregroundStyle(.primary)

                    Button {
                        UIPasteboard.general.string = savedUDID
                        statusMessage = "ÄÃ£ sao chÃ©p UDID."
                    } label: {
                        Label("Sao chÃ©p UDID", systemImage: "doc.on.doc")
                    }

                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Label("XÃ³a UDID ÄÃ£ lÆ°u", systemImage: "trash")
                    }
                } else {
                    Label("ChÆ°a lÆ°u UDID", systemImage: "info.circle")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                HStack {
                    Label("Chá»©ng chá» ÄÃ£ mua", systemImage: "checkmark.seal")
                        .font(.headline)
                    Spacer()
                    Text("\(certificates.count)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    certificateSummary(value: activeCertificateCount, title: "CÃ²n háº¡n", color: .green)
                    certificateSummary(value: expiringCertificateCount, title: "Sáº¯p háº¿t háº¡n", color: .orange)
                    certificateSummary(
                        value: certificates.filter { $0.isExpired }.count,
                        title: "Háº¿t háº¡n",
                        color: .red
                    )
                }
                .padding(.vertical, 4)

                if certificates.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 27))
                            .foregroundStyle(.secondary)
                        Text("ChÆ°a cÃ³ chá»©ng chá»")
                            .font(.subheadline.weight(.medium))
                        Text("ThÃªm thÃ´ng tin chá»©ng chá» ÄÃ£ mua Äá» SignZ theo dÃµi ngÃ y háº¿t háº¡n offline.")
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
                    Label("ThÃªm chá»©ng chá» ÄÃ£ mua", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            } header: {
                Text("Quáº£n lÃ½ háº¡n chá»©ng chá»")
            } footer: {
                Text("ThÃ´ng tin chá»©ng chá» ÄÆ°á»£c nháº­p vÃ  lÆ°u cá»¥c bá» trÃªn thiáº¿t bá». SignZ tá»± tÃ­nh sá» ngÃ y cÃ²n láº¡i dá»±a trÃªn ngÃ y háº¿t háº¡n báº¡n cung cáº¥p.")
            }

            Section {
                Label("Báº£o máº­t vÃ  quyá»n riÃªng tÆ°", systemImage: "hand.raised")
                    .font(.headline)

                Text("UDID ÄÆ°á»£c lÆ°u cá»¥c bá» trong iOS Keychain cá»§a á»©ng dá»¥ng SignZ. Danh sÃ¡ch chá»©ng chá» vÃ  ngÃ y háº¿t háº¡n ÄÆ°á»£c lÆ°u cá»¥c bá» báº±ng bá» nhá» á»©ng dá»¥ng. SignZ khÃ´ng tá»± Äá»ng gá»­i cÃ¡c dá»¯ liá»u nÃ y Äáº¿n mÃ¡y chá»§.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Text("LÆ°u Ã½: thÃ´ng tin ngÃ y háº¿t háº¡n do báº¡n nháº­p chá» lÃ  lá»ch theo dÃµi cÃ¡ nhÃ¢n. á»¨ng dá»¥ng khÃ´ng thá» xÃ¡c minh chá»©ng chá» cÃ²n ÄÆ°á»£c nhÃ  cung cáº¥p kÃ½, cÃ²n hiá»u lá»±c trÃªn mÃ¡y chá»§ Apple, hoáº·c UDID ÄÃ£ thá»±c sá»± ÄÆ°á»£c ÄÄng kÃ½ chá» báº±ng cÃ¡ch lÆ°u mÃ£ vÃ  ngÃ y thÃ¡ng.")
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
        .navigationTitle("UDID thiáº¿t bá»")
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
            "XÃ³a UDID ÄÃ£ lÆ°u khá»i SignZ?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("XÃ³a UDID", role: .destructive, action: deleteUDID)
            Button("Há»§y", role: .cancel) {}
        } message: {
            Text("Thao tÃ¡c nÃ y chá» xÃ³a báº£n UDID ÄÆ°á»£c lÆ°u trong Keychain cá»§a SignZ. CÃ¡c báº£n ghi chá»©ng chá» sáº½ khÃ´ng bá» xÃ³a.")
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
                         ? "ÄÃ£ háº¿t háº¡n"
                         : "CÃ²n \(certificate.daysRemaining) ngÃ y")
                        .font(.caption)
                        .foregroundStyle(certificateStatusColor(certificate))
                }

                Spacer()

                Text(certificate.isExpired ? "Háº¿t háº¡n" : (certificate.daysRemaining <= 30 ? "Sáº¯p háº¿t háº¡n" : "CÃ²n háº¡n"))
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(certificateStatusColor(certificate).opacity(0.12))
                    .foregroundStyle(certificateStatusColor(certificate))
                    .clipShape(Capsule())
            }

            Text("Háº¿t háº¡n: \(formattedDate(certificate.expirationDate))")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 5) {
                Image(systemName: udidMatchesSaved(certificate.udid) ? "checkmark.circle.fill" : "exclamationmark.circle")
                Text(udidMatchesSaved(certificate.udid) ? "UDID trÃ¹ng vá»i UDID Äang lÆ°u" : "UDID khÃ¡c hoáº·c chÆ°a lÆ°u")
            }
            .font(.caption2)
            .foregroundStyle(udidMatchesSaved(certificate.udid) ? .green : .orange)

            HStack {
                Button {
                    certificateToEdit = certificate
                    showingCertificateEditor = true
                } label: {
                    Label("Sá»­a", systemImage: "pencil")
                        .font(.caption)
                }

                Spacer()

                Button(role: .destructive) {
                    deleteCertificate(certificate)
                } label: {
                    Label("XÃ³a", systemImage: "trash")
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
        statusMessage = "ÄÃ£ lÆ°u thÃ´ng tin chá»©ng chá» trÃªn thiáº¿t bá»."
    }

    private func deleteCertificate(_ certificate: SignZCertificateRecord) {
        certificates.removeAll { $0.id == certificate.id }
        SignZCertificateStore.save(certificates)
        statusMessage = "ÄÃ£ xÃ³a báº£n ghi chá»©ng chá»."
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
            statusMessage = "UDID khÃ´ng ÄÃºng Äá»nh dáº¡ng. HÃ£y kiá»m tra láº¡i mÃ£."
            return
        }

        let status = SignZUDIDKeychain.save(value)
        if status == errSecSuccess {
            savedUDID = value
            enteredUDID = ""
            statusMessage = "ÄÃ£ lÆ°u UDID an toÃ n trong Keychain."
        } else {
            statusMessage = "KhÃ´ng thá» lÆ°u UDID. Lá»i Keychain: \(status)."
        }
    }

    private func deleteUDID() {
        let status = SignZUDIDKeychain.delete()
        if status == errSecSuccess {
            savedUDID = nil
            enteredUDID = ""
            statusMessage = "ÄÃ£ xÃ³a UDID khá»i SignZ."
        } else {
            statusMessage = "KhÃ´ng thá» xÃ³a UDID. Lá»i Keychain: \(status)."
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
                Section("ThÃ´ng tin chá»©ng chá»") {
                    TextField("TÃªn chá»©ng chá»", text: $name)
                    TextField("UDID ÄÆ°á»£c ÄÄng kÃ½", text: $udid)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .font(.system(.footnote, design: .monospaced))
                }

                Section("Thá»i háº¡n") {
                    DatePicker("NgÃ y mua", selection: $purchaseDate, displayedComponents: .date)
                    DatePicker("NgÃ y háº¿t háº¡n", selection: $expirationDate, in: purchaseDate..., displayedComponents: .date)
                }

                Section {
                    Text("ÄÃ¢y lÃ  dá»¯ liá»u theo dÃµi do báº¡n tá»± nháº­p. SignZ khÃ´ng xÃ¡c minh tráº¡ng thÃ¡i chá»©ng chá» vá»i Apple hoáº·c nhÃ  cung cáº¥p.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(existingID == nil ? "ThÃªm chá»©ng chá»" : "Sá»­a chá»©ng chá»")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Há»§y") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("LÆ°u") {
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
