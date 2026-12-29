//
//  ContentView.swift
//  Feather
//
//  Created by samara on 10.04.2025.
//

import SwiftUI
import CoreData
import NimbleViews

struct LibraryView: View {
    @StateObject var downloadManager = DownloadManager.shared
    @StateObject var updateManager = UpdateManager.shared

    @State private var _selectedInfoAppPresenting: AnyApp?
    @State private var _selectedSigningAppPresenting: AnyApp?
    @State private var _selectedInstallAppPresenting: AnyApp?
    @State private var _isImportingPresenting = false
    @State private var _isDownloadingPresenting = false
    @State private var _alertDownloadString = ""
    @State private var _updateCheckRotation = 0.0
    @State private var _isUpdateCheckCompleteVisible = false
    @State private var _selectedAppUUIDs: Set<String> = []
    @State private var _editMode: EditMode = .inactive
    @State private var _searchText = ""

    @Namespace private var _namespace

    // Lọc và sắp xếp ứng dụng theo từ khóa tìm kiếm
    private func filteredAndSortedApps<T>(from apps: FetchedResults<T>) -> [T]
    where T: NSManagedObject {
        apps.filter {
            _searchText.isEmpty ||
            (($0.value(forKey: "name") as? String)?
                .localizedCaseInsensitiveContains(_searchText) ?? false)
        }
    }

    private var _filteredSignedApps: [Signed] {
        filteredAndSortedApps(from: _signedApps)
    }

    private var _filteredImportedApps: [Imported] {
        filteredAndSortedApps(from: _importedApps)
    }

    @FetchRequest(
        entity: Signed.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Signed.date, ascending: false)],
        animation: .snappy
    ) private var _signedApps: FetchedResults<Signed>

    @FetchRequest(
        entity: Imported.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Imported.date, ascending: false)],
        animation: .snappy
    ) private var _importedApps: FetchedResults<Imported>

    @FetchRequest(
        entity: AltSource.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \AltSource.name, ascending: true)],
        animation: .snappy
    ) private var _sources: FetchedResults<AltSource>

    // MARK: - Thư viện: Bố cục 2 cột theo phong cách Nguồn (Sources)
    var body: some View {
        NBNavigationView("Thư Viện") {
            HStack(alignment: .top, spacing: 12) {
                // Cột trái: Các tệp IPA đã nhập (đang chờ ký)
                VStack(alignment: .leading, spacing: 12) {
                    columnHeader("Nhập File", count: _filteredImportedApps.count)

                    ScrollView {
                        LazyVStack(spacing: 10) {
                            if _filteredImportedApps.isEmpty {
                                emptyState(
                                    icon: "tray",
                                    title: "Chưa Có File IPA",
                                    message: "Hãy nhập tệp IPA để bắt đầu."
                                )
                            } else {
                                ForEach(_filteredImportedApps, id: \.objectID) { app in
                                    LibraryCellView(
                                        app: app,
                                        selectedInfoAppPresenting: $_selectedInfoAppPresenting,
                                        selectedSigningAppPresenting: $_selectedSigningAppPresenting,
                                        selectedInstallAppPresenting: $_selectedInstallAppPresenting,
                                        selectedAppUUIDs: $_selectedAppUUIDs
                                    )
                                    .compatMatchedTransitionSource(
                                        id: app.uuid ?? "",
                                        ns: _namespace
                                    )
                                }
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .frame(minWidth: 0)

                // Cột phải: Các tệp IPA đã ký
                VStack(alignment: .leading, spacing: 12) {
                    columnHeader("Đã Ký", count: _filteredSignedApps.count)

                    ScrollView {
                        LazyVStack(spacing: 10) {
                            if _filteredSignedApps.isEmpty {
                                emptyState(
                                    icon: "checkmark.seal",
                                    title: "Chưa Có IPA Đã Ký",
                                    message: "Ứng dụng sau khi ký sẽ xuất hiện tại đây."
                                )
                            } else {
                                ForEach(_filteredSignedApps, id: \.objectID) { app in
                                    LibraryCellView(
                                        app: app,
                                        selectedInfoAppPresenting: $_selectedInfoAppPresenting,
                                        selectedSigningAppPresenting: $_selectedSigningAppPresenting,
                                        selectedInstallAppPresenting: $_selectedInstallAppPresenting,
                                        selectedAppUUIDs: $_selectedAppUUIDs
                                    )
                                    .compatMatchedTransitionSource(
                                        id: app.uuid ?? "",
                                        ns: _namespace
                                    )
                                }
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .frame(minWidth: 0)
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .font(.system(size: 13))
            .background(Color(.systemGroupedBackground))
            .searchable(
                text: $_searchText,
                placement: .platform(),
                prompt: "Tìm kiếm ứng dụng..."
            )
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation {
                            _editMode = _editMode.isEditing ? .inactive : .active
                        }
                    } label: {
                        Text(_editMode.isEditing ? "Xong" : "Sửa")
                    }
                }

                if _editMode.isEditing {
                    NBToolbarButton(
                        "Xóa",
                        systemImage: "trash",
                        isDisabled: _selectedAppUUIDs.isEmpty
                    ) {
                        _bulkDeleteSelectedApps()
                    }
                } else {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Task { await _checkForUpdates() }
                        } label: {
                            Image(
                                systemName: _isUpdateCheckCompleteVisible
                                    ? "checkmark.circle.fill"
                                    : "arrow.triangle.2.circlepath"
                            )
                            .rotationEffect(.degrees(_updateCheckRotation))
                            .animation(
                                updateManager.isChecking
                                    ? .linear(duration: 0.8).repeatForever(autoreverses: false)
                                    : .default,
                                value: _updateCheckRotation
                            )
                        }
                        .disabled(updateManager.isChecking)
                        .accessibilityLabel("Kiểm tra cập nhật")
                    }

                    NBToolbarMenu(
                        systemImage: "plus",
                        style: .icon,
                        placement: .topBarTrailing
                    ) {
                        _importActions()
                    }
                }
            }
            .environment(\.editMode, $_editMode)
            .sheet(item: $_selectedInfoAppPresenting) { app in
                LibraryInfoView(app: app.base)
            }
            .sheet(item: $_selectedInstallAppPresenting) { app in
                InstallPreviewView(app: app.base, isSharing: app.archive)
                    .presentationDetents([.height(200)])
                    .presentationDragIndicator(.visible)
            }
            .fullScreenCover(item: $_selectedSigningAppPresenting) { app in
                SigningView(app: app.base)
                    .compatNavigationTransition(
                        id: app.base.uuid ?? "",
                        ns: _namespace
                    )
            }
            #if targetEnvironment(macCatalyst)
            .fileImporter(
                isPresented: $_isImportingPresenting,
                allowedContentTypes: [.ipa, .tipa],
                allowsMultipleSelection: true
            ) { result in
                guard let urls = try? result.get() else { return }
                importURLs(urls)
            }
            #else
            .sheet(isPresented: $_isImportingPresenting) {
                FileImporterRepresentableView(
                    allowedContentTypes: [.ipa, .tipa],
                    allowsMultipleSelection: true,
                    onDocumentsPicked: { urls in
                        guard !urls.isEmpty else { return }
                        importURLs(urls)
                    }
                )
                .ignoresSafeArea()
            }
            #endif
            .alert("Nhập từ URL", isPresented: $_isDownloadingPresenting) {
                TextField("Đường dẫn (URL)", text: $_alertDownloadString)
                    .textInputAutocapitalization(.never)
                Button("Hủy", role: .cancel) {
                    _alertDownloadString = ""
                }
                Button("Xác nhận") {
                    if let url = URL(string: _alertDownloadString) {
                        _ = downloadManager.startDownload(
                            from: url,
                            id: "FeatherManualDownload_\(UUID().uuidString)"
                        )
                    }
                }
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: Notification.Name("Feather.installApp")
                )
            ) { _ in
                if let latest = _signedApps.first {
                    _selectedInstallAppPresenting = AnyApp(base: latest)
                }
            }
            .onChange(of: _editMode) { mode in
                if mode == .inactive {
                    _selectedAppUUIDs.removeAll()
                }
            }
            .onChange(of: updateManager.isChecking) { isChecking in
                _handleUpdateCheckStateChange(isChecking)
            }
        }
    }

    // Tiêu đề của mỗi cột kèm số lượng ứng dụng
    private func columnHeader(_ title: String, count: Int) -> some View {
        HStack(spacing: 5) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
            Spacer(minLength: 0)
            Text("\(count)")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 2)
    }

    // Giao diện hiển thị khi cột chưa có ứng dụng nào
    private func emptyState(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .multilineTextAlignment(.center)
            Text(message)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
        .padding(.vertical, 30)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 18)
        )
    }

    // Xử lý nhập danh sách tệp từ URL cục bộ
    private func importURLs(_ urls: [URL]) {
        for url in urls {
            let id = "FeatherManualDownload_\(UUID().uuidString)"
            let download = downloadManager.startArchive(from: url, id: id)
            try? downloadManager.handlePachageFile(url: url, dl: download)
        }
    }

    // Menu tùy chọn nhập ứng dụng
    @ViewBuilder
    private func _importActions() -> some View {
        Button("Nhập từ Tệp", systemImage: "folder") {
            _isImportingPresenting = true
        }
        Button("Nhập từ URL", systemImage: "globe") {
            _isDownloadingPresenting = true
        }
    }

    // Xóa hàng loạt ứng dụng đã chọn
    private func _bulkDeleteSelectedApps() {
        let selectedApps = _getAllApps().filter { app in
            guard let uuid = app.uuid else { return false }
            return _selectedAppUUIDs.contains(uuid)
        }

        for app in selectedApps {
            Storage.shared.deleteApp(for: app)
        }
        _selectedAppUUIDs.removeAll()
    }

    private func _getAllApps() -> [AppInfoPresentable] {
        var allApps: [AppInfoPresentable] = []
        allApps.append(contentsOf: _filteredSignedApps)
        allApps.append(contentsOf: _filteredImportedApps)
        return allApps
    }

    // Kiểm tra bản cập nhật mới từ các nguồn
    private func _checkForUpdates() async {
        let localApps = _signedApps.map { $0 as AppInfoPresentable } +
                        _importedApps.map { $0 as AppInfoPresentable }

        await updateManager.checkForUpdates(
            sources: Array(_sources),
            localApps: localApps
        )
    }

    // Hiệu ứng xoay biểu tượng khi đang kiểm tra cập nhật
    private func _handleUpdateCheckStateChange(_ isChecking: Bool) {
        if isChecking {
            _isUpdateCheckCompleteVisible = false
            _updateCheckRotation = 0
            withAnimation(.linear(duration: 0.8).repeatForever(autoreverses: false)) {
                _updateCheckRotation = 360
            }
        } else {
            withAnimation(.none) {
                _updateCheckRotation = 0
            }
            _isUpdateCheckCompleteVisible = true
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 900_000_000)
                if !updateManager.isChecking {
                    _isUpdateCheckCompleteVisible = false
                }
            }
        }
    }
}
