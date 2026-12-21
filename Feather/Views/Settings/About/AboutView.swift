
import SwiftUI
import NimbleViews

struct AboutView: View {
    private let adminURL = URL(
        string: "https://www.facebook.com/share/158ggHBZxUa/?mibextid=wwXIfr"
    )!

    var body: some View {
        NBList(.localized("About")) {

            // SignZ - compact header
            Section {
                HStack(spacing: 11) {
                    FRAppIconView(size: 44)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("SignZ")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(Color.accentColor)

                        HStack(spacing: 4) {
                            Text(.localized("Version"))
                            Text(Bundle.main.version)
                        }
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.vertical, 2)
            }
            .listRowBackground(EmptyView())

            // Credits - entire card opens Facebook
            NBSection(.localized("Credits")) {
                Link(destination: adminURL) {
                    HStack(spacing: 11) {
                        Image("AdminAvatar")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 48, height: 48)
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Tunzg")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.primary)

                            Text("Nhà phát triển")
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)

                            Text("Liên hệ Admin · Facebook")
                                .font(.system(size: 11))
                                .foregroundStyle(Color.accentColor)
                        }

                        Spacer(minLength: 0)

                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 3)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .font(.system(size: 14))
        .listStyle(.insetGrouped)
        .tint(.accentColor)
    }
}
