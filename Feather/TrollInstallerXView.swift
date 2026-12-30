import SwiftUI
import UIKit
import NimbleViews

/// Trang TrollInstallerX độc lập, lấy release và IPA trực tiếp từ GitHub của alfiecg24.
struct TrollInstallerXView: View {
    @State private var releases: [TrollInstallerXRelease] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var noticeMessage: String?
    @State private var searchText = ""

    private let accent = Color(red: 0.10, green: 0.43, blue: 0.78)
    private let releasesURL = URL(string: "https://api.github.com/repos/alfiecg24/TrollInstallerX/releases?per_page=100")!
    private let githubURL = URL(string: "https://github.com/alfiecg24/TrollInstallerX/releases")!
    private let latestIPA = URL(string: "https://github.com/alfiecg24/TrollInstallerX/releases/download/1.0.3/TrollInstallerX.ipa")!

    private var latestRelease: TrollInstallerXRelease? { releases.first }
    private var filteredReleases: [TrollInstallerXRelease] {
        guard !searchText.isEmpty else { return releases }
        return releases.filter {
            $0.tagName.localizedCaseInsensitiveContains(searchText) ||
            ($0.name ?? "").localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NBNavigationView("TrollInstallerX") {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("TrollInstallerX")
                            .font(.system(size: 23, weight: .bold))
                        Text("Tải trình cài đặt TrollStore từ nhà phát triển alfiecg24.")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }

                    latestCard

                    HStack {
                        Label("Danh sách phiên bản", systemImage: "clock.arrow.circlepath")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                        Text("\(releases.count) bản")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 9) {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField("Tìm phiên bản…", text: $searchText)
                            .font(.system(size: 14))
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 11)
                    .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))

                    if isLoading && releases.isEmpty {
                        ProgressView("Đang tải phiên bản…")
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else if let errorMessage, releases.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(errorMessage).font(.system(size: 12)).foregroundStyle(.secondary)
                            Button("Thử lại", action: loadReleases)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(accent)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    } else if filteredReleases.isEmpty {
                        Text("Không tìm thấy phiên bản.")
                            .font(.system(size: 12)).foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity).padding()
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(filteredReleases) { release in releaseRow(release) }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Khả năng tương thích")
                            .font(.system(size: 15, weight: .semibold))
                        Text("TrollInstallerX là công cụ cài TrollStore, không phải jailbreak. Theo thông tin dự án, công cụ hỗ trợ nhiều thiết bị trên iOS 14.0–16.6.1; một số trường hợp iOS 17.0 beta chỉ hỗ trợ thiết bị arm64. Hãy kiểm tra hướng dẫn của nhà phát triển trước khi sử dụng.")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Button {
                            UIApplication.shared.open(githubURL)
                        } label: {
                            Label("Trang GitHub chính thức", systemImage: "arrow.up.right.square")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(accent)
                    }
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: loadReleases) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(isLoading)
                }
            }
            .onAppear {
                if releases.isEmpty { loadReleases() }
            }
            .alert("Thông báo", isPresented: Binding(
                get: { noticeMessage != nil },
                set: { if !$0 { noticeMessage = nil } }
            )) {
                Button("Đóng", role: .cancel) { noticeMessage = nil }
            } message: {
                Text(noticeMessage ?? "")
            }
        }
    }

    private var latestCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                TrollInstallerXAppIcon(size: 52, cornerRadius: 14)
                VStack(alignment: .leading, spacing: 3) {
                    Text("TrollInstallerX").font(.system(size: 18, weight: .bold))
                    Text("alfiecg24 • \(latestRelease?.tagName ?? "v1.0.3")")
                        .font(.system(size: 12)).foregroundStyle(.secondary)
                    Text("TrollStore Installer • IPA")
                        .font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
                }
                Spacer()
                Text("Mới nhất")
                    .font(.system(size: 9, weight: .bold)).foregroundStyle(accent)
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(accent.opacity(0.10), in: Capsule())
            }

            Button(action: downloadLatest) {
                Label("Tải TrollInstallerX \(latestRelease?.tagName ?? "v1.0.3")", systemImage: "arrow.down.circle.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                    .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
            }
            .buttonStyle(.plain).foregroundStyle(accent)

            Text("Tệp tải xong sẽ xuất hiện ở cột Đã Tải trong App JB. Bạn có thể chọn Nhập vào Thư viện để ký.")
                .font(.system(size: 11)).foregroundStyle(.secondary)
        }
        .padding(15)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private func releaseRow(_ release: TrollInstallerXRelease) -> some View {
        HStack(spacing: 10) {
            TrollInstallerXAppIcon(size: 38, cornerRadius: 11)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text("TrollInstallerX \(release.tagName)")
                        .font(.system(size: 13, weight: .semibold))
                    if release.id == latestRelease?.id {
                        Text("Mới nhất").font(.system(size: 9, weight: .bold)).foregroundStyle(accent)
                    }
                }
                Text(release.ipaAsset == nil ? "Xem ghi chú phát hành" : "Có tệp IPA đính kèm")
                    .font(.system(size: 10)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 2)
            Button { download(release) } label: {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 22)).foregroundStyle(accent)
                    .frame(width: 34, height: 38)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Tải TrollInstallerX \(release.tagName)")
        }
        .padding(.horizontal, 10).padding(.vertical, 8)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private func loadReleases() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        var request = URLRequest(url: releasesURL)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("SignZ-iOS-App", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                if let error {
                    errorMessage = "Không thể kết nối GitHub: \(error.localizedDescription)"
                    return
                }
                guard let http = response as? HTTPURLResponse,
                      (200...299).contains(http.statusCode), let data else {
                    errorMessage = "GitHub không trả về danh sách phiên bản hợp lệ."
                    return
                }
                do {
                    releases = try JSONDecoder().decode([TrollInstallerXRelease].self, from: data)
                        .filter { !$0.isDraft && !$0.isPrerelease }
                } catch {
                    errorMessage = "Không đọc được dữ liệu phiên bản từ GitHub."
                }
            }
        }.resume()
    }

    private func downloadLatest() {
        if let release = latestRelease {
            download(release)
        } else {
            startDownload(latestIPA, version: "1.0.3")
        }
    }

    private func download(_ release: TrollInstallerXRelease) {
        guard let asset = release.ipaAsset, let url = URL(string: asset.downloadURL) else {
            UIApplication.shared.open(URL(string: release.htmlURL) ?? githubURL)
            noticeMessage = "Bản phát hành này không có IPA đính kèm. Đã mở trang GitHub để bạn xem tài sản phát hành."
            return
        }
        startDownload(url, version: release.tagName)
    }

    private func startDownload(_ url: URL, version: String) {
        _ = DownloadManager.shared.startDownload(
            from: url,
            id: "FeatherManualDownload_Jailbreak_TrollInstallerX_\(version)_\(UUID().uuidString)"
        )
        noticeMessage = "Đã bắt đầu tải TrollInstallerX \(version). Theo dõi tiến trình ở cột Đã Tải trong App JB."
    }
}

private struct TrollInstallerXRelease: Decodable, Identifiable {
    let id: Int
    let tagName: String
    let name: String?
    let htmlURL: String
    let isDraft: Bool
    let isPrerelease: Bool
    let assets: [TrollInstallerXAsset]

    var ipaAsset: TrollInstallerXAsset? {
        assets.first { URL(fileURLWithPath: $0.name).pathExtension.lowercased() == "ipa" || URL(fileURLWithPath: $0.name).pathExtension.lowercased() == "tipa" }
    }

    enum CodingKeys: String, CodingKey {
        case id, name, assets
        case tagName = "tag_name"
        case htmlURL = "html_url"
        case isDraft = "draft"
        case isPrerelease = "prerelease"
    }
}

private struct TrollInstallerXAsset: Decodable {
    let name: String
    let downloadURL: String
    enum CodingKeys: String, CodingKey {
        case name
        case downloadURL = "browser_download_url"
    }
}


struct TrollInstallerXAppIcon: View {
    var size: CGFloat
    var cornerRadius: CGFloat

    private let iconURL = URL(string: "https://i.imgur.com/lQt6WqH.png")

    var body: some View {
        AsyncImage(url: iconURL) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .empty, .failure:
                ZStack {
                    LinearGradient(
                        colors: [Color(red: 0.10, green: 0.42, blue: 0.78), Color(red: 0.16, green: 0.72, blue: 0.88)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: size * 0.48, weight: .semibold))
                        .foregroundStyle(.white)
                }
            @unknown default:
                Color.gray.opacity(0.2)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .accessibilityLabel("Biểu tượng TrollInstallerX")
    }
}
