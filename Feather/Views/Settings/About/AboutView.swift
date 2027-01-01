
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

            let cardWidth = min(
                270,
                max(0, geometry.size.width - 12)
            )

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 12) {

                    // APP SIGNZ
                    HStack(spacing: 9) {

                        FRAppIconView(size: 36)

                        VStack(alignment: .leading, spacing: 2) {

                            Text("App SignZ")
                                .font(
                                    .system(
                                        size: 16,
                                        weight: .bold,
                                        design: .rounded
                                    )
                                )
                                .foregroundStyle(blue)

                            Text("Phiên bản \(Bundle.main.version)")
                                .font(.system(size: 10.5))
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 9)
                    .frame(width: cardWidth, alignment: .leading)
                    .background {
                        RoundedRectangle(
                            cornerRadius: 17,
                            style: .continuous
                        )
                        .fill(.ultraThinMaterial)
                    }
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 17,
                            style: .continuous
                        )
                        .stroke(
                            Color.primary.opacity(0.10),
                            lineWidth: 0.7
                        )
                    }

                    // GHI CÔNG
                    HStack(spacing: 7) {

                        Image(systemName: "exclamationmark")
                            .font(
                                .system(
                                    size: 13,
                                    weight: .bold
                                )
                            )
                            .foregroundStyle(blue)
                            .frame(width: 27, height: 27)
                            .signZAboutGlass(shape: Circle())

                        Text("Ghi công")
                            .font(
                                .system(
                                    size: 16,
                                    weight: .bold
                                )
                            )
                            .foregroundStyle(.primary)

                        Spacer(minLength: 0)
                    }
                    .frame(width: cardWidth)

                    // TÁC GIẢ
                    VStack(spacing: 9) {

                        HStack(spacing: 9) {

                            Image("AdminAvatar")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 37, height: 37)
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 2) {

                                Text("Tunzg")
                                    .font(
                                        .system(
                                            size: 14,
                                            weight: .bold
                                        )
                                    )
                                    .foregroundStyle(.primary)

                                Text("Nhà phát triển")
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(.secondary)
                            }

                            Spacer(minLength: 0)
                        }

                        // CHỈ GIỮ FACEBOOK ADMIN
                        Link(destination: adminURL) {

                            HStack(spacing: 8) {

                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 15))

                                Text("Facebook Admin")
                                    .font(
                                        .system(
                                            size: 12,
                                            weight: .semibold
                                        )
                                    )
                            }
                            .foregroundStyle(blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 35)
                            .signZAboutGlass(
                                shape: RoundedRectangle(
                                    cornerRadius: 13,
                                    style: .continuous
                                ),
                                interactive: true
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(11)
                    .frame(width: cardWidth)
                    .background {
                        RoundedRectangle(
                            cornerRadius: 17,
                            style: .continuous
                        )
                        .fill(.ultraThinMaterial)
                    }
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 17,
                            style: .continuous
                        )
                        .stroke(
                            Color.primary.opacity(0.10),
                            lineWidth: 0.7
                        )
                    }
                }
                .frame(width: cardWidth)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, 10)
                .padding(.trailing, 5)
                .padding(.bottom, 12)
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
        .background(Color.clear)
        .tint(blue)
    }
}

// MARK: - About Liquid Glass

private struct SignZAboutGlassModifier<S: Shape>: ViewModifier {

    let shape: S
    var interactive = false

    func body(content: Content) -> some View {

        if #available(iOS 26.0, *) {

            content.glassEffect(
                interactive
                    ? .regular.interactive()
                    : .regular,
                in: shape
            )

        } else {

            content
                .background(.ultraThinMaterial, in: shape)
                .overlay {
                    shape.stroke(
                        Color.primary.opacity(0.10),
                        lineWidth: 0.7
                    )
                }
        }
    }
}

private extension View {

    func signZAboutGlass<S: Shape>(
        shape: S,
        interactive: Bool = false
    ) -> some View {

        modifier(
            SignZAboutGlassModifier(
                shape: shape,
                interactive: interactive
            )
        )
    }
}
