//
//  SignZGlassDesign.swift
//  SignZ
//
//  Reusable Liquid Glass-inspired components.
//  Compatible with the project's iOS 16 deployment target.
//  Uses SwiftUI Material rather than the iOS 26-only glassEffect API.
//

import SwiftUI

/// Shared translucent surface for cards, rows and compact panels.
struct SignZGlassSurface: View {
    var cornerRadius: CGFloat = 18
    var lineOpacity: CGFloat = 0.42

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(lineOpacity),
                                Color.white.opacity(0.10),
                                Color.white.opacity(0.24)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 0.5)
                    .padding(.horizontal, 1)
                    .padding(.top, 1)
                    .frame(height: 1)
            }
            .shadow(color: .black.opacity(0.055), radius: 10, x: 0, y: 4)
    }
}

/// Glass background used by grouped Form rows.
struct SignZGlassRowBackground: View {
    var body: some View {
        SignZGlassSurface(cornerRadius: 15, lineOpacity: 0.34)
            .padding(.vertical, 1)
    }
}

/// Subtle backdrop which lets the translucent surfaces read as glass.
struct SignZGlassBackdrop: View {
    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
            LinearGradient(
                colors: [
                    Color.accentColor.opacity(0.055),
                    Color.clear,
                    Color.cyan.opacity(0.035)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color.white.opacity(0.22))
                .frame(width: 230, height: 230)
                .blur(radius: 55)
                .offset(x: -125, y: -260)
            Circle()
                .fill(Color.accentColor.opacity(0.055))
                .frame(width: 250, height: 250)
                .blur(radius: 65)
                .offset(x: 150, y: 360)
        }
        .ignoresSafeArea()
    }
}

/// Apply to custom buttons to get a consistent glass interaction.
struct SignZGlassButtonStyle: ButtonStyle {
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
                            .strokeBorder(
                                Color.white.opacity(prominent ? 0.62 : 0.38),
                                lineWidth: 1
                            )
                    }
            }
            .foregroundStyle(prominent ? Color.accentColor : Color.primary)
            .shadow(
                color: .black.opacity(configuration.isPressed ? 0.025 : 0.07),
                radius: configuration.isPressed ? 3 : 8,
                x: 0,
                y: configuration.isPressed ? 1 : 4
            )
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

/// Glass capsule used for small status/count labels.
struct SignZGlassBadge: View {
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
