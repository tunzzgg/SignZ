import SwiftUI
import UIKit
import UniformTypeIdentifiers
import NimbleViews

/// A separate local repository for IPA packages intended for jailbroken devices.
/// This view stores selected packages; it does not install them on iOS.
struct JailbreakAppsView: View {
    @State private var packages: [JBPackage] = []
    @State private var isImporterPresented = false
    @State private var errorMessage: String?
    @State private var packageToDelete: JBPackage?
    @State private var isDownloadURLPresented = false
    @State private var downloadURLString = ""
    @State private var noticeMessage: String?

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)

    var body: some View {
        NBNavigationView("App JB") {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ứng dụng Jailbreak")
                                .font(.system(size: 23, weight: .bold))
                            Text("Lưu trữ và quản lý các gói IPA dành cho JB.")
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        addButton
                    }

                    HStack {
                        Label("App JB", systemImage: "hammer.fill")
                            .font(.system(size: 17, weight: .semibold))
                        Spacer()
                        Text("\(packages.count)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.secondary.opacity(0.12), in: Capsule())
                    }

                    if packages.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "shippingbox")
                                .font(.system(size: 34))
                                .foregroundStyle(.secondary)
                            Text("Chưa Có Ứng Dụng JB")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Nhấn nút + để nhập các tệp IPA hoặc TIPA vào kho ứng dụng Jailbreak riêng.")
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 38)
                        .padding(.horizontal, 20)
                        .background(Color(uiColor: .secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 22))
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(packages) { package in
                                packageRow(package)
                            }
                        }
                    }

                    VStack(spacing: 10) {
                        Button {
                            isImporterPresented = true
                        } label: {
                            Label("Nhập IPA từ Tệp", systemImage: "folder.badge.plus")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 15))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(accent)

                        Button {
                            isDownloadURLPresented = true
                        } label: {
                            Label("Tải ứng dụng JB từ URL", systemImage: "arrow.down.circle")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 15))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(accent)
                    }

                    Text("Ứng dụng trong App JB có thể được chuyển vào Thư Viện ứng dụng thông thường để tiếp tục xem thông tin và ký. Tải từ URL sẽ tự động được xử lý và thêm vào mục Nhập File khi tải hoàn tất.")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Nhập từ Tệp", systemImage: "folder") {
                            isImporterPresented = true
                        }
                        Button("Tải từ URL", systemImage: "globe") {
                            isDownloadURLPresented = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Thêm ứng dụng JB")
                }
            }
            .alert("Tải ứng dụng JB", isPresented: $isDownloadURLPresented) {
                TextField("https://example.com/app.ipa", text: $downloadURLString)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                Button("Hủy", role: .cancel) { downloadURLString = "" }
                Button("Tải xuống") { startDownloadFromURL() }
            } message: {
                Text("Dán liên kết tải trực tiếp đến tệp .ipa hoặc .tipa. Sau khi tải và xử lý thành công, ứng dụng sẽ tự xuất hiện trong Thư Viện > Nhập File.")
            }
            .alert("Thông báo", isPresented: Binding(
                get: { noticeMessage != nil },
                set: { if !$0 { noticeMessage = nil } }
            )) {
                Button("Đóng", role: .cancel) { noticeMessage = nil }
            } message: {
                Text(noticeMessage ?? "")
            }
            .fileImporter(
                isPresented: $isImporterPresented,
                allowedContentTypes: Self.supportedTypes,
                allowsMultipleSelection: true
            ) { result in
                importPackages(result)
            }
            .alert("Không thể nhập tệp", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("Đóng", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Đã xảy ra lỗi.")
            }
            .confirmationDialog(
                "Xóa ứng dụng này khỏi kho App JB?",
                isPresented: Binding(
                    get: { packageToDelete != nil },
                    set: { if !$0 { packageToDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Xóa", role: .destructive) {
                    if let packageToDelete { deletePackage(packageToDelete) }
                    packageToDelete = nil
                }
                Button("Hủy", role: .cancel) { packageToDelete = nil }
            }
            .onAppear(perform: reloadPackages)
        }
    }

    private var addButton: some View {
        Button { isImporterPresented = true } label: {
            Image(systemName: "plus")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 42, height: 42)
                .background(.ultraThinMaterial, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Thêm ứng dụng JB")
    }

    private func packageRow(_ package: JBPackage) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.zipper")
                .font(.system(size: 22))
                .foregroundStyle(accent)
                .frame(width: 46, height: 46)
                .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(package.name)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(2)
                Text(package.details)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button {
                addPackageToLibrary(package)
            } label: {
                Image(systemName: "square.and.arrow.down.on.square")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(accent)
                    .frame(width: 34, height: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Thêm \(package.name) vào Thư Viện")

            Button(role: .destructive) {
                packageToDelete = package
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 15, weight: .medium))
                    .frame(width: 32, height: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Xóa \(package.name)")
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 16))
    }

    /// Sends a locally stored JB package through Feather's existing import pipeline.
    /// The imported copy is registered in Core Data and appears in Library > Nhập File.
    private func addPackageToLibrary(_ package: JBPackage) {
        let download = DownloadManager.shared.startArchive(
            from: package.url,
            id: "SignZJBImport_\(UUID().uuidString)"
        )
        do {
            try DownloadManager.shared.handlePachageFile(url: package.url, dl: download)
            noticeMessage = "Đã gửi \(package.name) vào quy trình nhập. Khi xử lý hoàn tất, ứng dụng sẽ xuất hiện trong Thư Viện > Nhập File."
        } catch {
            noticeMessage = "Không thể thêm ứng dụng: \(error.localizedDescription)"
        }
    }

    /// Downloads a direct IPA/TIPA URL using the app's existing download manager.
    /// DownloadManager then invokes the same package handler used by LibraryView.
    private func startDownloadFromURL() {
        let rawValue = downloadURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        downloadURLString = ""
        guard let url = URL(string: rawValue),
              let scheme = url.scheme?.lowercased(),
              ["https", "http"].contains(scheme),
              ["ipa", "tipa"].contains(url.pathExtension.lowercased()) else {
            noticeMessage = "Liên kết không hợp lệ. Hãy dùng URL tải trực tiếp có đuôi .ipa hoặc .tipa."
            return
        }

        _ = DownloadManager.shared.startDownload(
            from: url,
            id: "FeatherManualDownload_SignZJB_\(UUID().uuidString)"
        )
        noticeMessage = "Đã bắt đầu tải ứng dụng JB. Khi tải và xử lý hoàn tất, ứng dụng sẽ tự xuất hiện trong Thư Viện > Nhập File."
    }

    private static var supportedTypes: [UTType] {
        [UTType(filenameExtension: "ipa") ?? .data,
         UTType(filenameExtension: "tipa") ?? .data]
    }

    private var packageDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AppJB", isDirectory: true)
    }

    private func importPackages(_ result: Result<[URL], Error>) {
        do {
            let urls = try result.get()
            try FileManager.default.createDirectory(
                at: packageDirectory,
                withIntermediateDirectories: true
            )

            for sourceURL in urls {
                let hasAccess = sourceURL.startAccessingSecurityScopedResource()
                defer {
                    if hasAccess { sourceURL.stopAccessingSecurityScopedResource() }
                }

                let ext = sourceURL.pathExtension.lowercased()
                guard ext == "ipa" || ext == "tipa" else { continue }

                var destination = packageDirectory.appendingPathComponent(sourceURL.lastPathComponent)
                if FileManager.default.fileExists(atPath: destination.path) {
                    let baseName = sourceURL.deletingPathExtension().lastPathComponent
                    destination = packageDirectory.appendingPathComponent(
                        "\(baseName)-\(UUID().uuidString.prefix(8)).\(ext)"
                    )
                }
                try FileManager.default.copyItem(at: sourceURL, to: destination)
            }
            reloadPackages()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func reloadPackages() {
        do {
            try FileManager.default.createDirectory(
                at: packageDirectory,
                withIntermediateDirectories: true
            )
            let urls = try FileManager.default.contentsOfDirectory(
                at: packageDirectory,
                includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey],
                options: [.skipsHiddenFiles]
            )
            packages = urls
                .filter { ["ipa", "tipa"].contains($0.pathExtension.lowercased()) }
                .map { JBPackage(url: $0) }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func deletePackage(_ package: JBPackage) {
        do {
            try FileManager.default.removeItem(at: package.url)
            reloadPackages()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct JBPackage: Identifiable {
    let url: URL
    var id: String { url.path }
    var name: String { url.deletingPathExtension().lastPathComponent }
    var details: String {
        let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        return "\(url.pathExtension.uppercased()) • \(ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file))"
    }
}
