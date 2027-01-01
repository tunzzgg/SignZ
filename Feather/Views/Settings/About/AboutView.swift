
import SwiftUI
import NimbleViews

struct AboutView: View {

    @State private var showAuthorInfo = false

    private let adminURL = URL(
        string: "https://www.facebook.com/share/158ggHBZxUa/?mibextid=wwXIfr"
    )!

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {

        ScrollView(showsIndicators: false) {

            VStack(alignment: .leading, spacing: 17) {

                // MARK: App Information

                HStack(spacing: 12) {

                    FRAppIconView(size: 49)

                    VStack(alignment: .leading, spacing: 5) {

                        Text("App SignZ")
                            .font(.system(
                                size: 21,
                                weight: .bold,
                                design: .rounded
                            ))
                            .foregroundStyle(.primary)

                        Text("Phiên bản \(Bundle.main.version)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                }
                .padding(13)
                .signZAboutGlass(
                    shape: RoundedRectangle(
                        cornerRadius: 19,
                        style: .continuous
                    )
                )

                // MARK: Credits Header

                HStack(spacing: 9) {

                    Button {
                        withAnimation(.spring(
                            response: 0.32,
                            dampingFraction: 0.82
                        )) {
                            showAuthorInfo.toggle()
                        }
                    } label: {

                        Text("!")
                            .font(.system(
                                size: 19,
                                weight: .bold
                            ))
                            .foregroundStyle(blue)
                            .frame(width: 34, height: 34)
                            .signZAboutGlass(
                                shape: Circle(),
                                interactive: true
                            )
                    }
                    .buttonStyle(.plain)

                    Text("Ghi công")
                        .font(.system(
                            size: 19,
                            weight: .bold,
                            design: .rounded
                        ))
                        .foregroundStyle(.primary)

                    Spacer()
                }

                // MARK: Author Information

                VStack(spacing: 12) {

                    Image("AdminAvatar")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 65, height: 65)
                        .clipShape(Circle())
                        .overlay {
                            Circle()
                                .stroke(
                                    Color.white.opacity(0.8),
                                    lineWidth: 1.5
                                )
                        }

                    VStack(spacing: 4) {

                        Text("Tunzg")
                            .font(.system(
                                size: 18,
                                weight: .bold
                            ))
                            .foregroundStyle(.primary)

                        Text("Nhà phát triển")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }

                    if showAuthorInfo {

                        Text("SignZ dựa trên Feather và được phát triển bởi Tunzg.")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                            .transition(.opacity.combined(
                                with: .move(edge: .top)
                            ))
                    }

                    // Contact button

                    Link(destination: adminURL) {

                        HStack(spacing: 9) {

                            Image(systemName: "envelope")
                                .font(.system(size: 16, weight: .semibold))

                            Text("Liên hệ")
                                .font(.system(
                                    size: 14,
                                    weight: .semibold
                                ))
                        }
                        .foregroundStyle(blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .signZAboutGlass(
                            shape: Capsule(),
                            interactive: true
                        )
                    }
                    .buttonStyle(.plain)

                    // Facebook button

                    Link(destination: adminURL) {

                        HStack(spacing: 9) {

                            Image(systemName: "person.crop.circle")
                                .font(.system(size: 16, weight: .semibold))

                            Text("Facebook Admin")
                                .font(.system(
                                    size: 13,
                                    weight: .medium
                                ))
                        }
                        .foregroundStyle(blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 39)
                        .signZAboutGlass(
                            shape: Capsule(),
                            interactive: true
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(15)
                .frame(maxWidth: .infinity)
                .signZAboutGlass(
                    shape: RoundedRectangle(
                        cornerRadius: 22,
                        style: .continuous
                    )
                )
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 14)
        }
        .background(Color.clear)
        .scrollContentBackground(.hidden)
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
                .background(
                    .ultraThinMaterial,
                    in: shape
                )
                .overlay {
                    shape.stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.8),
                                Color.primary.opacity(0.06),
                                Color.white.opacity(0.4)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
                }
                .shadow(
                    color: .black.opacity(0.035),
                    radius: 6,
                    x: 0,
                    y: 2
                )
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
