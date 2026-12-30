import SwiftUI
import UIKit
import NimbleViews

/// App JB gồm hai cột có chiều rộng bằng nhau.
struct JailbreakAppsView: View {
    private let jailbreakAppCount = 2

    var body: some View {
        NBNavigationView("App JB") {
            GeometryReader { geometry in
                let spacing: CGFloat = 12
                let columnWidth = max(0, (geometry.size.width - 24 - spacing) / 2)

                HStack(alignment: .top, spacing: spacing) {
                    // Cột trái: ứng dụng JB.
                    VStack(alignment: .leading, spacing: 10) {
                        columnTitle("Ứng Dụng JB", subtitle: "Chọn công cụ", count: jailbreakAppCount)

                        ScrollView {
                            LazyVStack(spacing: 10) {
                                NavigationLink {
                                    DopamineVersionsView()
                                } label: {
                                    appCard(
                                        icon: AnyView(DopamineAppIcon(size: 42, cornerRadius: 12)),
                                        name: "Dopamine",
                                        detail: "opa334 • v3.0.13"
                                    )
                                }
                                .buttonStyle(.plain)

                                NavigationLink {
                                    TrollInstallerXView()
                                } label: {
                                    appCard(
                                        icon: AnyView(TrollInstallerXAppIcon(size: 42, cornerRadius: 12)),
                                        name: "TrollInstallerX",
                                        detail: "alfiecg24 • v1.0.3"
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .scrollIndicators(.hidden)
                    }
                    .frame(width: columnWidth, height: geometry.size.height, alignment: .topLeading)

                    // Cột phải: IPA tải xuống, chờ nhập vào Thư viện.
                    JailbreakDownloadsView()
                        .frame(width: columnWidth, height: geometry.size.height, alignment: .topLeading)
                }
                .padding(.horizontal, 12)
                .padding(.top, 14)
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
                .background(Color(uiColor: .systemGroupedBackground))
            }
            .background(Color(uiColor: .systemGroupedBackground))
        }
    }

    private func columnTitle(_ title: String, subtitle: String, count: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)
                Spacer(minLength: 2)
                Text("\\(count)")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.secondary.opacity(0.12), in: Capsule())
            }
            Text(subtitle)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
    }

    private func appCard(icon: AnyView, name: String, detail: String) -> some View {
        HStack(spacing: 8) {
            icon
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(detail)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text("Xem phiên bản và tải xuống")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(9)
        .frame(maxWidth: .infinity, minHeight: 70, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
        .contentShape(RoundedRectangle(cornerRadius: 14))
    }
}
