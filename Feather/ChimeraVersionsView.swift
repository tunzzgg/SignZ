import SwiftUI
import UIKit
import NimbleViews

/// Trang phiên bản Chimera và tải IPA từ kho CoolStar.
struct ChimeraVersionsView: View {
    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)

    private struct ChimeraBuild: Identifiable {
        let version: String
        let compatibility: String
        let filename: String

        var id: String { filename }

        var downloadURL: URL {
            URL(string: "https://raw.githubusercontent.com/coolstar/electra-ipas/master/chimera/\(filename)")!
        }
    }

    // Các tên file được đối chiếu với thư mục chimera trong kho electra-ipas.
    private let builds: [ChimeraBuild] = [
        ChimeraBuild(version: "1.6.5", compatibility: "iOS 12.0–12.1.4", filename: "1.6.5-12.0-12.5.ipa"),
        ChimeraBuild(version: "1.6.5", compatibility: "iOS 12.2–12.5.7", filename: "1.6.5-12.2-12.5.ipa"),
        ChimeraBuild(version: "1.6.4", compatibility: "iOS 12.0–12.5", filename: "1.6.4-12.0-12.5.ipa"),
        ChimeraBuild(version: "1.6.4", compatibility: "iOS 12.2–12.5", filename: "1.6.4-12.2-12.5.ipa"),
        ChimeraBuild(version: "1.6.2", compatibility: "iOS 12.0–12.5", filename: "1.6.2-12.0-12.5.ipa"),
        ChimeraBuild(version: "1.6.2", compatibility: "iOS 12.2–12.5", filename: "1.6.2-12.2-12.5.ipa"),
        ChimeraBuild(version: "1.4.0", compatibility: "iOS 12.0–12.4", filename: "1.4.0-12.0-12.4.ipa"),
        ChimeraBuild(version: "1.4.0", compatibility: "iOS 12.2–12.4", filename: "1.4.0-12.2-12.4.ipa")
    ]

    var body: some View {
        NBNavigationView("Chimera") {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    header

                    VStack(alignment: .leading, spacing: 9) {
                        HStack {
                            Label("Danh sách phiên bản", systemImage: "clock.arrow.circlepath")
                                .font(.system(size: 16, weight: .semibold))
                            Spacer()
                            Text("\(builds.count) gói IPA")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }

                        ForEach(builds) { build in
                            buildRow(build)
                        }
                    }

                    officialLinks

                    Text("Lưu ý: Dải iOS trong tên gói là thông tin phân loại của kho tải. Khả năng jailbreak còn phụ thuộc thiết bị và phiên bản iOS cụ thể. Hãy kiểm tra hướng dẫn chính thức trước khi cài đặt.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ChimeraAppIcon(size: 58, cornerRadius: 16)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Chimera")
                        .font(.system(size: 22, weight: .bold))
                    Text("Electra Team")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Text("Jailbreak cho iOS 12")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(accent)
                }
            }

            Text("Chọn phiên bản IPA phù hợp với thiết bị và phiên bản iOS của bạn.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 19)
        )
    }

    private func buildRow(_ build: ChimeraBuild) -> some View {
        HStack(spacing: 11) {
            ChimeraAppIcon(size: 42, cornerRadius: 11)

            VStack(alignment: .leading, spacing: 3) {
                Text("Chimera \(build.version)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)

                Text("\(build.compatibility) • IPA")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 4)

            Button {
                // Dùng tiền tố manual để hiện tiến trình tải trong SignZ.
                // DownloadManager sẽ gọi FR.handlePackageFile() khi tải xong,
                // sau đó giải nén IPA và thêm ứng dụng vào Thư viện.
                _ = DownloadManager.shared.startDownload(
                    from: build.downloadURL,
                    id: "FeatherManualDownload_Chimera_\(build.filename)_\(UUID().uuidString)"
                )
            } label: {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(accent)
                    .frame(width: 38, height: 42)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Tải Chimera \(build.version)")
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 14)
        )
    }

    private var officialLinks: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Nguồn chính thức")
                .font(.system(size: 15, weight: .semibold))

            Link(destination: URL(string: "https://github.com/coolstar/chimera-ipas")!) {
                Label("GitHub coolstar/chimera-ipas", systemImage: "arrow.up.right.square")
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(accent)

            Link(destination: URL(string: "https://github.com/coolstar/electra-ipas/tree/master/chimera")!) {
                Label("Kho IPA Chimera", systemImage: "folder")
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(accent)

            Link(destination: URL(string: "https://chimera.coolstar.org/")!) {
                Label("Trang chủ Chimera", systemImage: "safari")
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(accent)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }
}

/// Icon Chimera tải từ trang chính thức; có icon thay thế khi mất mạng.
struct ChimeraAppIcon: View {
    var size: CGFloat
    var cornerRadius: CGFloat

    private let iconURL = URL(string: "https://chimera.coolstar.org/img/icon.png")!

    var body: some View {
        AsyncImage(url: iconURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.20, green: 0.72, blue: 0.74),
                            Color(red: 0.10, green: 0.43, blue: 0.56)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "circle.hexagongrid.fill")
                        .font(.system(size: size * 0.43))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .accessibilityLabel("Biểu tượng Chimera")
    }
}
