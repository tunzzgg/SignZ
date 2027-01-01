import SwiftUI
import UIKit

/// Shared translucent surfaces for SignZ settings pages.
struct SignZSettingsGlassSurface: View {
    var cornerRadius: CGFloat = 18
    var lineOpacity: CGFloat = 0.42

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    var body: some View {
        Group {
            if #available(iOS 26.0, *) {
                shape
                    .fill(.clear)
                    .glassEffect(.regular, in: shape)
                    .overlay {
                        shape.strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(lineOpacity),
                                    Color.white.opacity(0.08),
                                    Color.white.opacity(0.25)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.8
                        )
                    }
            } else {
                shape
                    .fill(.ultraThinMaterial)
                    .overlay {
                        shape.strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(lineOpacity),
                                    Color.primary.opacity(0.06),
                                    Color.white.opacity(0.24)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.8
                        )
                    }
                    .shadow(color: .black.opacity(0.045), radius: 9, x: 0, y: 3)
            }
        }
    }
}

struct SignZSettingsGlassRowBackground: View {
    var body: some View {
        SignZSettingsGlassSurface(cornerRadius: 15, lineOpacity: 0.34)
            .padding(.vertical, 1)
    }
}

/// A single, calm backdrop keeps all settings pages visually consistent.
struct SignZSettingsGlassBackdrop: View {
    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)

            LinearGradient(
                colors: [
                    Color.accentColor.opacity(0.045),
                    Color.clear,
                    Color.cyan.opacity(0.025)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 230, height: 230)
                .blur(radius: 58)
                .offset(x: -130, y: -280)

            Circle()
                .fill(Color.accentColor.opacity(0.045))
                .frame(width: 250, height: 250)
                .blur(radius: 68)
                .offset(x: 150, y: 350)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

struct SignZSettingsGlassButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background {
                SignZSettingsGlassSurface(cornerRadius: 15, lineOpacity: prominent ? 0.58 : 0.38)
            }
            .foregroundStyle(prominent ? Color.accentColor : Color.primary)
            .shadow(
                color: .black.opacity(configuration.isPressed ? 0.025 : 0.055),
                radius: configuration.isPressed ? 3 : 8,
                x: 0,
                y: configuration.isPressed ? 1 : 4
            )
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct SignZSettingsGlassBadge: View {
    let title: String
    var color: Color = .accentColor

    var body: some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background {
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay {
                        Capsule().strokeBorder(Color.white.opacity(0.48), lineWidth: 0.8)
                    }
            }
    }
}
