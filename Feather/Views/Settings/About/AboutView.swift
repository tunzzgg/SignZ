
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

            VStack(alignment: .leading, spacing: 10) {

                // APP SIGNZ
                HStack(spacing: 10) {

                    FRAppIconView(size: 39)

                    VStack(alignment: .leading, spacing: 2) {

                        Text("App SignZ")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(blue)

                        Text("Phiên bản \(Bundle.main.version)")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background {
                    RoundedRectangle(
                        cornerRadius: 20,
                        style: .continuous
                    )
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 20,
                            style: .continuous
                        )
                        .stroke(
                            Color.primary.opacity(0.10),
                            lineWidth: 0.7
                        )
                    }
                }

                // TÁC GIẢ
                VStack(spacing: 9) {

                    HStack(spacing: 9) {

                        Image("AdminAvatar")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {

                            Text("Tunzg")
                                .font(
                                    .system(
                                        size: 15,
                                        weight: .bold
                                    )
                                )
                                .foregroundStyle(.primary)

                            Text("Nhà phát triển")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }

                    Link(destination: adminURL) {

                        HStack(spacing: 8) {

                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 15))

                            Text("Facebook Admin")
                                .font(
                                    .system(
                                        size: 13,
                                        weight: .semibold
                                    )
                                )
                        }
                        .foregroundStyle(blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 39)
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
                .padding(11)
                .background {
                    RoundedRectangle(
                        cornerRadius: 20,
                        style: .continuous
                    )
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 20,
                            style: .continuous
                        )
                        .stroke(
                            Color.primary.opacity(0.10),
                            lineWidth: 0.7
                        )
                    }
                }
            }
            .frame(maxWidth: 330)
            .frame(maxWidth: .infinity)
            // Đưa cụm nội dung lên ngang khu vực nút chữ i.
            .padding(.top, geometry.size.height * 0.42)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .top
            )
        }
        .background(Color.clear)
        .tint(blue)
    }
}
