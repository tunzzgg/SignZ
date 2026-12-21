//
//  LibraryCellView.swift
//  Feather
//
//  Thẻ ứng dụng gọn cho màn hình Thư viện hai cột.
//

import SwiftUI
import NimbleExtensions
import NimbleViews

struct LibraryCellView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.editMode) private var editMode
    @ObservedObject private var updateManager = UpdateManager.shared

    @State private var _signedUpdateConfirmation: AppUpdate?
    @State private var _isSignedUpdateConfirmationPresented = false

    var certInfo: Date.ExpirationInfo? {
        Storage.shared.getCertificate(from: app)?.expiration?.expirationInfo()
    }

    var certRevoked: Bool {
        Storage.shared.getCertificate(from: app)?.revoked == true
    }

    var app: AppInfoPresentable

    @Binding var selectedInfoAppPresenting: AnyApp?
    @Binding var selectedSigningAppPresenting: AnyApp?
    @Binding var selectedInstallAppPresenting: AnyApp?
    @Binding var selectedAppUUIDs: Set<String>

    private var isRegular: Bool {
        horizontalSizeClass != .compact
    }

    private var isEditing: Bool {
        editMode?.wrappedValue == .active
    }

    private var isSelected: Bool {
        guard let uuid = app.uuid else { return false }
        return selectedAppUUIDs.contains(uuid)
    }

    private var appName: String {
        app.name ?? "Không rõ"
    }

    private var appVersion: String {
        app.version ?? "Không rõ"
    }

    private var appIdentifier: String {
        app.identifier ?? ""
    }

    private func toggleSelection() {
        guard let uuid = app.uuid else { return }

        if selectedAppUUIDs.contains(uuid) {
            selectedAppUUIDs.remove(uuid)
        } else {
            selectedAppUUIDs.insert(uuid)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 9) {
                if isEditing {
                    Button(action: toggleSelection) {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                    }
                    .buttonStyle(.borderless)
                    .padding(.top, 12)
                    .accessibilityLabel(isSelected ? "Bỏ chọn ứng dụng" : "Chọn ứng dụng")
                }

                appIcon

                VStack(alignment: .leading, spacing: 3) {
                    Text(appName)
                        .font(.system(size: isRegular ? 13 : 12, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(appVersion)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    if !appIdentifier.isEmpty {
                        Text(appIdentifier)
                            .font(.system(size: 9))
                            .foregroundStyle(.tertiary)
                            .lineLimit(2)
                            .truncationMode(.middle)
                            .textSelection(.enabled)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if !isEditing {
                actionButtons
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    isSelected && isEditing
                    ? Color.accentColor.opacity(0.12)
                    : Color(.secondarySystemGroupedBackground)
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.045), lineWidth: 0.7)
        }
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .onTapGesture {
            if isEditing {
                toggleSelection()
            }
        }
        .swipeActions {
            if !isEditing {
                deleteAction
            }
        }
        .contextMenu {
            if !isEditing {
                contextActions
            }
        }
        .confirmationDialog(
            "Có bản cập nhật mới",
            isPresented: $_isSignedUpdateConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Cài đặt phiên bản hiện tại", systemImage: "square.and.arrow.down") {
                selectedInstallAppPresenting = AnyApp(base: app)
            }

            if let update = _signedUpdateConfirmation {
                Button("Tải bản cập nhật", systemImage: "arrow.down.circle") {
                    startUpdateDownload(update)
                }
            }

            Button("Hủy", role: .cancel) {}
        } message: {
            if let update = _signedUpdateConfirmation {
                Text(verbatim: "\(update.appName) \(update.remoteVersion)")
            }
        }
    }

    private var appIcon: some View {
        FRAppIconView(app: app, size: 44)
            .overlay(alignment: .topTrailing) {
                if updateManager.update(for: app) != nil {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.accentColor)
                        .background(
                            Circle()
                                .fill(Color(.systemBackground))
                                .frame(width: 16, height: 16)
                        )
                        .offset(x: 4, y: -4)
                        .accessibilityLabel("Có bản cập nhật mới")
                }
            }
            .accessibilityHidden(true)
    }

    private var actionButtons: some View {
        HStack(spacing: 0) {
            iconButton("info.circle", label: "Xem thông tin") {
                selectedInfoAppPresenting = AnyApp(base: app)
            }

            if let update = updateManager.update(for: app) {
                iconButton("arrow.down.circle", label: "Cập nhật") {
                    if app.isSigned {
                        _signedUpdateConfirmation = update
                        _isSignedUpdateConfirmationPresented = true
                    } else {
                        startUpdateDownload(update)
                    }
                }
            } else if app.isSigned {
                iconButton("square.and.arrow.down", label: "Cài đặt") {
                    selectedInstallAppPresenting = AnyApp(base: app)
                }
            } else {
                iconButton("square.and.arrow.down", label: "Cài đặt") {
                    selectedInstallAppPresenting = AnyApp(base: app)
                }
            }

            if app.isSigned {
                iconButton("signature", label: "Ký lại") {
                    selectedSigningAppPresenting = AnyApp(base: app)
                }

                iconButton("square.and.arrow.up", label: "Xuất IPA") {
                    selectedInstallAppPresenting = AnyApp(base: app, archive: true)
                }
            } else {
                iconButton("signature", label: "Ký") {
                    selectedSigningAppPresenting = AnyApp(base: app)
                }
            }

            Spacer(minLength: 0)
            deleteButton
        }
        .padding(.top, 2)
    }

    private func iconButton(
        _ systemName: String,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 29, height: 27)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(label)
        .help(label)
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            Storage.shared.deleteApp(for: app)
        } label: {
            Image(systemName: "trash")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.red)
                .frame(width: 29, height: 27)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel("Xóa ứng dụng")
        .help("Xóa ứng dụng")
    }

    @ViewBuilder
    private var deleteAction: some View {
        Button("Xóa", systemImage: "trash", role: .destructive) {
            Storage.shared.deleteApp(for: app)
        }
    }

    @ViewBuilder
    private var contextActions: some View {
        Button("Xem thông tin", systemImage: "info.circle") {
            selectedInfoAppPresenting = AnyApp(base: app)
        }

        if let update = updateManager.update(for: app) {
            Button("Cập nhật", systemImage: "arrow.down.circle") {
                if app.isSigned {
                    _signedUpdateConfirmation = update
                    _isSignedUpdateConfirmationPresented = true
                } else {
                    startUpdateDownload(update)
                }
            }
        }

        if app.isSigned {
            if let identifier = app.identifier {
                Button("Mở ứng dụng", systemImage: "app.badge.checkmark") {
                    UIApplication.openApp(with: identifier)
                }
            }

            Button("Cài đặt", systemImage: "square.and.arrow.down") {
                selectedInstallAppPresenting = AnyApp(base: app)
            }

            Button("Ký lại", systemImage: "signature") {
                selectedSigningAppPresenting = AnyApp(base: app)
            }

            Button("Xuất IPA", systemImage: "square.and.arrow.up") {
                selectedInstallAppPresenting = AnyApp(base: app, archive: true)
            }
        } else {
            Button("Cài đặt", systemImage: "square.and.arrow.down") {
                selectedInstallAppPresenting = AnyApp(base: app)
            }

            Button("Ký", systemImage: "signature") {
                selectedSigningAppPresenting = AnyApp(base: app)
            }
        }

        Divider()

        Button("Xóa", systemImage: "trash", role: .destructive) {
            Storage.shared.deleteApp(for: app)
        }
    }

    private func startUpdateDownload(_ update: AppUpdate) {
        _ = DownloadManager.shared.startDownload(
            from: update.downloadURL,
            id: "FeatherManualDownload_Update_\(update.localUUID)",
            sourceProvenance: update.sourceProvenance
        )
    }
}
