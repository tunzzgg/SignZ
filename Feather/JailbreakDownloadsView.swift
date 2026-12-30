import SwiftUI

/// Cột hiển thị IPA tải từ App JB. Người dùng chủ động nhập từng tệp vào Thư viện.
struct JailbreakDownloadsView: View {
    @StateObject private var downloadManager = DownloadManager.shared
    @State private var importingIDs: Set<String> = []
    @State private var alertMessage: String?

    private var activeDownloads: [Download] {
        downloadManager.manualDownloads.filter { downloadManager.isJailbreakDownload($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .center, spacing: 4) {
                    Text("Đã Tải")
                        .font(.system(size: 16, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 2)
                    Text(String(downloadManager.completedJailbreakDownloads.count + activeDownloads.count))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.secondary.opacity(0.12), in: Capsule())
                }
                Text("IPA đã tải, chờ nhập vào Thư viện")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .topLeading)

            ScrollView {
                LazyVStack(spacing: 9) {
                    ForEach(activeDownloads, id: \.id) { download in
                        activeDownloadRow(download)
                    }

                    ForEach(downloadManager.completedJailbreakDownloads) { item in
                        completedDownloadRow(item)
                    }

                    if activeDownloads.isEmpty && downloadManager.completedJailbreakDownloads.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "arrow.down.to.line")
                                .font(.system(size: 25, weight: .light))
                                .foregroundStyle(.tertiary)
                            Text("Chưa Có Ứng Dụng")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Text("Ứng dụng tải từ cột bên trái sẽ xuất hiện tại đây.")
                                .font(.system(size: 10))
                                .foregroundStyle(.tertiary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .padding(.horizontal, 5)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        .alert("Thông báo", isPresented: Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )) {
            Button("Đóng", role: .cancel) { alertMessage = nil }
        } message: {
            Text(alertMessage ?? "")
        }
    }

    private func activeDownloadRow(_ download: Download) -> some View {
        JailbreakActiveDownloadRow(download: download)
    }

    private func completedDownloadRow(_ item: JailbreakDownloadedIPA) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                Image(systemName: "doc.zipper")
                    .font(.system(size: 21))
                    .foregroundStyle(.green)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.appName)
                        .font(.system(size: 11, weight: .bold))
                        .lineLimit(1)
                    Text(item.version.isEmpty ? item.fileName : "Phiên bản \(item.version)")
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
                Button(role: .destructive) {
                    downloadManager.removeJailbreakDownload(item)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .padding(5)
                }
                .buttonStyle(.plain)
            }

            Button {
                importItem(item)
            } label: {
                HStack(spacing: 4) {
                    if importingIDs.contains(item.id) {
                        ProgressView().scaleEffect(0.75)
                    } else {
                        Image(systemName: "square.and.arrow.down")
                    }
                    Text("Nhập vào Thư viện")
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .font(.system(size: 10, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)
            .disabled(importingIDs.contains(item.id))
        }
        .padding(9)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 13))
    }

    private func importItem(_ item: JailbreakDownloadedIPA) {
        importingIDs.insert(item.id)
        downloadManager.importJailbreakDownload(item) { error in
            importingIDs.remove(item.id)
            if let error {
                alertMessage = "Không thể nhập IPA: \(error.localizedDescription)"
            } else {
                alertMessage = "Đã nhập \(item.appName) vào Thư viện. Bạn có thể mở Thư viện → Nhập File để ký ứng dụng."
            }
        }
    }

    private func displayName(for id: String) -> String {
        let parts = id.replacingOccurrences(of: "FeatherManualDownload_Jailbreak_", with: "").components(separatedBy: "_")
        guard parts.count >= 2 else { return "Ứng dụng Jailbreak" }
        return "\(parts[0]) v\(parts[1])"
    }
}


private struct JailbreakActiveDownloadRow: View {
    @ObservedObject var download: Download

    private var displayName: String {
        let parts = download.id.replacingOccurrences(of: "FeatherManualDownload_Jailbreak_", with: "").components(separatedBy: "_")
        guard parts.count >= 2 else { return "Ứng dụng Jailbreak" }
        return "\(parts[0]) v\(parts[1])"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(displayName)
                        .font(.system(size: 11, weight: .semibold))
                        .lineLimit(2)
                    Text("Đang tải…")
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            ProgressView(value: download.progress)
            Text("\(Int(download.progress * 100))%")
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(9)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 13))
    }
}
