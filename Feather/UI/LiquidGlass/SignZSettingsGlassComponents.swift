import SwiftUI
import UIKit

// Unique names prevent conflicts with types already declared in SignZLiquidGlassEngine.swift.
struct SignZSettingsGlassSurface: View {
    var cornerRadius: CGFloat = 18
    var lineOpacity: CGFloat = 0.42

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(lineOpacity),
                                     Color.white.opacity(0.10),
                                     Color.white.opacity(0.24)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: .black.opacity(0.055), radius: 10, x: 0, y: 4)
    }
}

struct SignZSettingsGlassRowBackground: View {
    var body: some View {
        SignZSettingsGlassSurface(cornerRadius: 15, lineOpacity: 0.34)
            .padding(.vertical, 1)
    }
}

struct SignZSettingsGlassBackdrop: View {
    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
            LinearGradient(
                colors: [Color.accentColor.opacity(0.055), .clear, Color.cyan.opacity(0.035)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle().fill(Color.white.opacity(0.22))
                .frame(width: 230, height: 230).blur(radius: 55)
                .offset(x: -125, y: -260)
            Circle().fill(Color.accentColor.opacity(0.055))
                .frame(width: 250, height: 250).blur(radius: 65)
                .offset(x: 150, y: 360)
        }
        .ignoresSafeArea()
    }
}

struct SignZSettingsGlassButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .strokeBorder(Color.white.opacity(prominent ? 0.62 : 0.38), lineWidth: 1)
                    }
            }
            .foregroundStyle(prominent ? Color.accentColor : Color.primary)
            .shadow(color: .black.opacity(configuration.isPressed ? 0.025 : 0.07),
                    radius: configuration.isPressed ? 3 : 8,
                    x: 0, y: configuration.isPressed ? 1 : 4)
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
                Capsule().fill(.ultraThinMaterial)
                    .overlay { Capsule().strokeBorder(Color.white.opacity(0.48), lineWidth: 0.8) }
            }
    }
}
