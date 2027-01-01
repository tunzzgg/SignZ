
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
                190,
                max(0, geometry.size.width - 8)
            )

            VStack(spacing: 0) {

                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 7) {

                    // APP SIGNZ
                    HStack(spacing: 7) {

                        FRAppIconView(size: 29)

                        VStack(alignment: .leading, spacing: 1) {

                            Text("App SignZ")
                                .font(.system(
                                    size: 12,
                                    weight: .bold,
                                    design: .rounded
                                ))
                                .foregroundStyle(blue)

                            Text("Phiên bản \(Bundle.main.version)")
                                .font(.system(size: 8.5))
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(8)
                    .frame(width: cardWidth)
                    .signZAboutCard(radius: 13)

                    // GHI CÔNG
                    HStack(spacing: 5) {

                        Image(systemName: "exclamationmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(blue)
                            .frame(width: 23, height: 23)
                            .signZAboutGlass(shape: Circle())

                        Text("Ghi công")
                            .font(.system(
                                size: 12,
                                weight: .bold
                            ))
                            .foregroundStyle(.primary)

                        Spacer(minLength: 0)
                    }
                    .frame(width: cardWidth)

                    // AUTHOR
                    VStack(spacing: 7) {

                        HStack(spacing: 7) {

                            Image("AdminAvatar")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 30, height: 30)
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 1) {

                                Text("Tunzg")
                                    .font(.system(
                                        size: 11.5,
                                        weight: .bold
                                    ))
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
                                    .font(.system(
                                        size: 10,
                                        weight: .semibold
                                    ))
                            }
                            .foregroundStyle(blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 29)
                            .signZAboutGlass(
                                shape: RoundedRectangle(
                                    cornerRadius: 11,
                                    style: .continuous
                                ),
                                interactive: true
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(8)
                    .frame(width: cardWidth)
                    .signZAboutCard(radius: 13)
                }
                .frame(width: cardWidth, alignment: .trailing)
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .bottomTrailing
            )
            .padding(.trailing, 4)
            .padding(.bottom, 8)
        }
        .background(Color.clear)
        .tint(blue)
    }
}

// MARK: - About Card

private struct SignZAboutCard: ViewModifier {

    let radius: CGFloat

    func body(content: Content) -> some View {

        content
            .background {
                RoundedRectangle(
                    cornerRadius: radius,
                    style: .continuous
                )
                .fill(.ultraThinMaterial)
            }
            .overlay {
                RoundedRectangle(
                    cornerRadius: radius,
                    style: .continuous
                )
                .stroke(
                    Color.primary.opacity(0.10),
                    lineWidth: 0.65
                )
            }
    }
}

// MARK: - Liquid Glass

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

    func signZAboutCard(radius: CGFloat) -> some View {
        modifier(SignZAboutCard(radius: radius))
    }
}
