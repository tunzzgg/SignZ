import SwiftUI
import UIKit
import NimbleViews

/// App JB với hai cột 50/50 và phần tiêu đề có chiều cao đồng nhất.
struct JailbreakAppsView: View {
    private let jailbreakAppCount = 2

    var body: some View {
        NBNavigationView("App JB") {
            GeometryReader { geometry in
                let spacing: CGFloat = 12
                let horizontalPadding: CGFloat = 12
                let columnWidth = max(0, (geometry.size.width - horizontalPadding * 2 - spacing) / 2)

                HStack(alignment: .top, spacing: spacing) {
                    VStack(alignment: .leading, spacing: 10) {
                        columnHeader(title: "Ứng Dụng JB", subtitle: "Chọn công cụ", count: jailbreakAppCount)
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                NavigationLink {
                                    DopamineVersionsView()
                                } label: {
                                    appCard(icon: AnyView(DopamineAppIcon(size: 42, cornerRadius: 12)), name: "Dopamine", detail: "opa334 • v3.0.13")
                                }
                                .buttonStyle(.plain)

                                NavigationLink {
                                    TrollInstallerXView()
                                } label: {
                                    appCard(icon: AnyView(TrollInstallerXAppIcon(size: 42, cornerRadius: 12)), name: "TrollInstallerX", detail: "alfiecg24 • v1.0.3")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .scrollIndicators(.hidden)
                    }
                    .frame(width: columnWidth, height: geometry.size.height, alignment: .topLeading)

                    JailbreakDownloadsView()
                        .frame(width: columnWidth, height: geometry.size.height, alignment: .topLeading)
                }
                .padding(.horizontal, horizontalPadding)
                .padding(.top, 14)
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
                .background(Color(uiColor: .systemGroupedBackground))
            }
            .background(Color(uiColor: .systemGroupedBackground))
        }
    }

    private func columnHeader(title: String, subtitle: String, count: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                Spacer(minLength: 1)
                Text(String(count))
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.secondary.opacity(0.12), in: Capsule())
            }
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .topLeading)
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
