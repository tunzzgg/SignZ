
import SwiftUI
import NimbleViews

struct AboutView: View {

    private let adminURL = URL(
        string: "https://www.facebook.com/share/158ggHBZxUa/?mibextid=wwXIfr"
    )!

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {

        GeometryReader { geometry in

            VStack(alignment: .trailing, spacing: 7) {

                // APP SIGNZ
                HStack(spacing: 8) {

                    FRAppIconView(size: 29)

                    VStack(alignment: .leading, spacing: 1) {

                        Text("App SignZ")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(blue)

                        Text("Phiên bản \(Bundle.main.version)")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 7)
                .background {
                    RoundedRectangle(
                        cornerRadius: 15,
                        style: .continuous
                    )
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                        .stroke(
                            Color.primary.opacity(0.10),
                            lineWidth: 0.7
                        )
                    }
                }

                // AUTHOR
                VStack(alignment: .leading, spacing: 7) {

                    HStack(spacing: 7) {

                        Image("AdminAvatar")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 30, height: 30)
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 1) {

                            Text("Tunzg")
                                .font(
                                    .system(
                                        size: 12,
                                        weight: .bold
                                    )
                                )
                                .foregroundStyle(.primary)

                            Text("Nhà phát triển")
                                .font(.system(size: 9))
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 0)
                    }

                    Link(destination: adminURL) {

                        HStack(spacing: 5) {

                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 11))

                            Text("Facebook Admin")
                                .font(
                                    .system(
                                        size: 10,
                                        weight: .semibold
                                    )
                                )
                        }
                        .foregroundStyle(blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 29)
                        .background {
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay {
                                    Capsule()
                                        .stroke(
                                            Color.primary.opacity(0.12),
                                            lineWidth: 0.7
                                        )
                                }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(8)
                .background {
                    RoundedRectangle(
                        cornerRadius: 15,
                        style: .continuous
                    )
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                        .stroke(
                            Color.primary.opacity(0.10),
                            lineWidth: 0.7
                        )
                    }
                }
            }
            .frame(width: min(geometry.size.width - 8, 205))
            .frame(
                maxWidth: .infinity,
                alignment: .trailing
            )
            .padding(.trailing, 3)
            .padding(.top, geometry.size.height * 0.42)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .topTrailing
            )
        }
        .background(Color.clear)
        .tint(blue)
    }
}
