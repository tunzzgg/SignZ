import SwiftUI
import UIKit
import NimbleViews

// MARK: - Dopamine entry

/// Trang Dopamine độc lập. Không cần sửa hoặc thay thế JailbreakAppsView.swift.
struct DopamineVersionsView: View {
    @State private var releases: [DopamineRelease] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let releasesURL = URL(string: "https://api.github.com/repos/opa334/Dopamine/releases?per_page=100")!
    private let officialURL = URL(string: "https://ellekit.space/dopamine/")!
    private let githubURL = URL(string: "https://github.com/opa334/Dopamine/releases")!

    private var latestRelease: DopamineRelease? { releases.first }

    private var filteredReleases: [DopamineRelease] {
        guard !searchText.isEmpty else { return releases }
        return releases.filter {
            $0.tagName.localizedCaseInsensitiveContains(searchText) ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NBNavigationView("Dopamine") {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Dopamine")
                            .font(.system(size: 23, weight: .bold))
                        Text("Xem phiên bản mới nhất và tải các bản phát hành chính thức.")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }

                    latestCard

                    HStack {
                        Label("Danh sách phiên bản Dopamine", systemImage: "clock.arrow.circlepath")
                            .font(.system(size: 16, weight: .semibold))
                        Spacer()
                        Text("\(releases.count) bản")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.secondary.opacity(0.12), in: Capsule())
                    }

                    HStack(spacing: 9) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                        TextField("Tìm phiên bản Dopamine...", text: $searchText)
                            .font(.system(size: 14))
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 11)
                    .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))

                    if isLoading && releases.isEmpty {
                        ProgressView("Đang tải danh sách phiên bản...")
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else if let errorMessage, releases.isEmpty {
                        VStack(alignment: .leading, spacing: 9) {
                            Text(errorMessage)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                            Button("Thử tải lại", action: loadReleases)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(accent)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    } else if filteredReleases.isEmpty {
                        Text("Không tìm thấy phiên bản phù hợp.")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(filteredReleases) { release in
                                releaseRow(release)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 9) {
                        Text("Nguồn chính thức")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Dopamine là jailbreak semi-untethered. Khả năng tương thích phụ thuộc phiên bản iOS và dòng thiết bị. Hãy đọc ghi chú phát hành và hướng dẫn chính thức trước khi cài đặt.")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Button {
                            UIApplication.shared.open(officialURL)
                        } label: {
                            Label("Trang chính thức Dopamine", systemImage: "safari")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(accent)
                        Button {
                            UIApplication.shared.open(githubURL)
                        } label: {
                            Label("Xem trên GitHub", systemImage: "arrow.up.right.square")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(accent)
                    }
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))

                    Text("SignZ lấy danh sách phiên bản trực tiếp từ GitHub Releases của opa334. Nếu bản phát hành không có tệp IPA/TIPA đính kèm, hãy mở trang phát hành để xem hướng dẫn và tài sản tải xuống.")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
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
        }
    }

    private var latestCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                DopamineAppIcon(size: 50, cornerRadius: 14)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Dopamine")
                        .font(.system(size: 18, weight: .bold))
                    Text("opa334 • \(latestRelease?.tagName ?? "Đang kiểm tra phiên bản")")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Text("iOS 15 trở lên • Rootless")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("Mới nhất")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(accent.opacity(0.10), in: Capsule())
            }

            Button {
                guard let release = latestRelease else {
                    loadReleases()
                    return
                }
                openDownload(for: release)
            } label: {
                Label("Tải Dopamine \(latestRelease?.tagName ?? "mới nhất")", systemImage: "arrow.down.circle.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
            }
            .buttonStyle(.plain)
            .foregroundStyle(accent)
            .disabled(latestRelease == nil)

            Button {
                UIApplication.shared.open(officialURL)
            } label: {
                Text("Trang chính thức")
                    .font(.system(size: 11, weight: .medium))
            }
            .buttonStyle(.plain)
            .foregroundStyle(accent)
        }
        .padding(15)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private func releaseRow(_ release: DopamineRelease) -> some View {
        HStack(spacing: 11) {
            DopamineAppIcon(size: 38, cornerRadius: 11)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("Dopamine \(release.tagName)")
                        .font(.system(size: 14, weight: .semibold))
                    if release.id == latestRelease?.id {
                        Text("Mới nhất")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(accent)
                    }
                }
                Text(release.assets.isEmpty ? "Xem ghi chú phát hành" : "\(release.assets.count) tệp đính kèm")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button {
                openDownload(for: release)
            } label: {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 23))
                    .foregroundStyle(accent)
                    .frame(width: 34, height: 38)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mở tải Dopamine \(release.tagName)")
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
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
                      (200...299).contains(http.statusCode),
                      let data else {
                    errorMessage = "GitHub không trả về danh sách phiên bản hợp lệ. Vui lòng thử lại."
                    return
                }
                do {
                    releases = try JSONDecoder().decode([DopamineRelease].self, from: data)
                        .filter { !$0.isDraft }
                    if releases.isEmpty {
                        errorMessage = "Hiện chưa tìm thấy bản phát hành công khai."
                    }
                } catch {
                    errorMessage = "Không đọc được dữ liệu phiên bản từ GitHub."
                }
            }
        }.resume()
    }

    private func openDownload(for release: DopamineRelease) {
        // Ưu tiên IPA/TIPA nếu GitHub Release có đính kèm.
        if let asset = release.assets.first(where: {
            let ext = URL(fileURLWithPath: $0.name).pathExtension.lowercased()
            return ext == "ipa" || ext == "tipa"
        }), let url = URL(string: asset.downloadURL) {
            // Dùng tiền tố manual để SignZ hiển thị tiến trình tải.
            // DownloadManager sẽ chuyển IPA/TIPA qua FR.handlePackageFile,
            // giải nén Payload và thêm ứng dụng vào Core Data/Thư viện.
            _ = DownloadManager.shared.startDownload(
                from: url,
                id: "FeatherManualDownload_Jailbreak_Dopamine_\(release.tagName)_\(UUID().uuidString)"
            )
            return
        }

        // Nếu release không có IPA/TIPA, mở trang release chính thức.
        if let url = URL(string: release.htmlURL) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Official Dopamine app icon

struct DopamineAppIcon: View {
    var size: CGFloat
    var cornerRadius: CGFloat

    private let iconURL = URL(string: "https://raw.githubusercontent.com/opa334/Dopamine/3.x/Application/Dopamine/Assets.xcassets/AppIcon.appiconset/Icon-60@3x.png")!

    var body: some View {
        AsyncImage(url: iconURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                ZStack {
                    LinearGradient(
                        colors: [Color(red: 0.20, green: 0.12, blue: 0.43), Color(red: 0.13, green: 0.52, blue: 0.77)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "drop.fill")
                        .font(.system(size: size * 0.48, weight: .medium))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .accessibilityLabel("Biểu tượng Dopamine chính thức")
    }
}

// MARK: - GitHub API models

private struct DopamineRelease: Decodable, Identifiable {
    let id: Int
    let tagName: String
    let name: String
    let htmlURL: String
    let isDraft: Bool
    let assets: [DopamineAsset]

    enum CodingKeys: String, CodingKey {
        case id
        case tagName = "tag_name"
        case name
        case htmlURL = "html_url"
        case isDraft = "draft"
        case assets
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        tagName = try container.decode(String.self, forKey: .tagName)
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? tagName
        htmlURL = try container.decode(String.self, forKey: .htmlURL)
        isDraft = try container.decodeIfPresent(Bool.self, forKey: .isDraft) ?? false
        assets = try container.decodeIfPresent([DopamineAsset].self, forKey: .assets) ?? []
    }
}

private struct DopamineAsset: Decodable {
    let name: String
    let downloadURL: String

    enum CodingKeys: String, CodingKey {
        case name
        case downloadURL = "browser_download_url"
    }
}
