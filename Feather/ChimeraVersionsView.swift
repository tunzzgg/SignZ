import SwiftUI
import UIKit
import NimbleViews

// MARK: - Chimera entry card
// Dùng component này ở bất kỳ màn hình nào muốn hiển thị thẻ Chimera.
// File này độc lập, không sửa JailbreakAppsView.swift.

struct ChimeraAppEntry: View {
    var body: some View {
        NavigationLink {
            ChimeraVersionsView()
        } label: {
            HStack(spacing: 13) {
                ChimeraAppIcon(size: 56, cornerRadius: 16)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Chimera")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.primary)

                    Text("Electra Team • Phiên bản mới nhất 1.6.5")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)

                    Text("Xem phiên bản và tải Chimera cho iOS 12")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(15)
            .background(
                Color(uiColor: .secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 19)
            )
            .contentShape(RoundedRectangle(cornerRadius: 19))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Chimera versions page

struct ChimeraVersionsView: View {
    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)

    private struct Build: Identifiable {
        let version: String
        let compatibility: String
        let filename: String
        var id: String { filename }

        var downloadURL: URL {
            URL(string: "https://github.com/coolstar/electra-ipas/raw/master/chimera/\(filename)")!
        }
    }

    // Các tên IPA khớp với danh sách tệp trong kho coolstar/electra-ipas.
    private let builds: [Build] = [
        Build(version: "1.6.5", compatibility: "iOS 12.0–12.5.7 • Nhánh 12.0–12.1.4", filename: "1.6.5-12.0-12.5.ipa"),
        Build(version: "1.6.5", compatibility: "iOS 12.2–12.5.7", filename: "1.6.5-12.2-12.5.ipa"),
        Build(version: "1.6.4", compatibility: "iOS 12.0–12.5", filename: "1.6.4-12.0-12.5.ipa"),
        Build(version: "1.6.4", compatibility: "iOS 12.2–12.5", filename: "1.6.4-12.2-12.5.ipa"),
        Build(version: "1.6.2", compatibility: "iOS 12.0–12.5", filename: "1.6.2-12.0-12.5.ipa"),
        Build(version: "1.6.2", compatibility: "iOS 12.2–12.5", filename: "1.6.2-12.2-12.5.ipa"),
        Build(version: "1.4.0", compatibility: "iOS 12.0–12.4", filename: "1.4.0-12.0-12.4.ipa"),
        Build(version: "1.4.0", compatibility: "iOS 12.2–12.4", filename: "1.4.0-12.2-12.4.ipa")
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
                            Text("\(builds.count) tệp")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }

                        ForEach(builds) { build in
                            buildRow(build)
                        }
                    }

                    officialLinks

                    Text("Lưu ý tương thích: Chimera hỗ trợ iOS 12.0–12.5.7, nhưng khả năng jailbreak còn phụ thuộc dòng chip và phiên bản iOS. Trên A7–A11, các phiên bản iOS 12.1.3–12.5.7 được hỗ trợ; A12 có một số giới hạn riêng. Hãy đọc thông tin trên trang chính thức trước khi cài.")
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
                    Text("Electra Team • Phiên bản 1.6.5")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Text("Jailbreak cho iOS 12")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(accent)
                }
            }

            Text("Chọn đúng gói IPA theo phiên bản iOS và thiết bị của bạn.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 19))
    }

    private func buildRow(_ build: Build) -> some View {
        HStack(spacing: 11) {
            ChimeraAppIcon(size: 42, cornerRadius: 11)

            VStack(alignment: .leading, spacing: 3) {
                Text("Chimera \(build.version)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)

                Text(build.compatibility)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)

                Text("IPA")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(accent)
            }

            Spacer(minLength: 4)

            Button {
                _ = DownloadManager.shared.startDownload(
                    from: build.downloadURL,
                    id: "SignZ_Chimera_\(build.filename)_\(UUID().uuidString)"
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
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private var officialLinks: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Nguồn chính thức")
                .font(.system(size: 15, weight: .semibold))

            Button {
                UIApplication.shared.open(URL(string: "https://chimera.coolstar.org/")!)
            } label: {
                Label("Trang Chimera", systemImage: "safari")
                    .font(.system(size: 13, weight: .semibold))
            }
            .buttonStyle(.plain)
            .foregroundStyle(accent)

            Button {
                UIApplication.shared.open(URL(string: "https://github.com/coolstar/chimera-ipas")!)
            } label: {
                Label("GitHub coolstar/chimera-ipas", systemImage: "arrow.up.right.square")
                    .font(.system(size: 13, weight: .semibold))
            }
            .buttonStyle(.plain)
            .foregroundStyle(accent)

            Button {
                UIApplication.shared.open(URL(string: "https://github.com/coolstar/electra-ipas/tree/master/chimera")!)
            } label: {
                Label("Kho tệp IPA Chimera", systemImage: "folder")
                    .font(.system(size: 13, weight: .semibold))
            }
            .buttonStyle(.plain)
            .foregroundStyle(accent)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Official Chimera icon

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
        .accessibilityLabel("Biểu tượng Chimera chính thức")
    }
}
