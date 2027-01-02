
import SwiftUI
import UIKit

enum SignZSettingsStyle {
    static let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    // Nền tự động thay đổi theo Light / Dark Mode.
    static let background = Color(uiColor: .systemBackground)
}

// MARK: - Settings Glass Card

struct SignZSettingsCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            content
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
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
        .clipShape(
            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
        )
    }
}

// MARK: - Settings Page Layout

struct SignZSettingsPageLayout<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Phủ toàn bộ vùng hiển thị, kể cả Safe Area.
                SignZSettingsStyle.background
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 7) {
                        content
                    }
                    .frame(
                        width: min(
                            max(geometry.size.width - 8, 0),
                            205
                        ),
                        alignment: .leading
                    )
                    .frame(
                        maxWidth: .infinity,
                        alignment: .trailing
                    )
                    .padding(.trailing, 3)
                    .padding(.top, 15)
                    .padding(.bottom, 25)
                }
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
            }
        }
        .background {
            SignZSettingsStyle.background
                .ignoresSafeArea()
        }
        .tint(SignZSettingsStyle.blue)
    }
}

// MARK: - Heading

struct SignZSettingsHeading: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(.primary)
            .padding(.top, 5)
    }
}

// MARK: - Note

struct SignZSettingsNote: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 9))
            .foregroundStyle(.secondary)
            .fixedSize(
                horizontal: false,
                vertical: true
            )
    }
}

// MARK: - Label

struct SignZSettingsLabel: View {
    let title: String
    let icon: String

    var body: some View {
        Label {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.primary)
        } icon: {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(SignZSettingsStyle.blue)
                .frame(width: 19)
        }
    }
}

// MARK: - Action Button

struct SignZSettingsAction: View {
    let title: String
    let icon: String
    var destructive = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)

                Text(title)

                Spacer(minLength: 0)
            }
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(
                destructive
                ? Color.red
                : SignZSettingsStyle.blue
            )
            .frame(minHeight: 29)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Toggle

struct SignZSettingsToggle: View {
    let title: String
    let icon: String

    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            SignZSettingsLabel(
                title: title,
                icon: icon
            )
        }
        .tint(SignZSettingsStyle.blue)
        .scaleEffect(0.9, anchor: .leading)
        .frame(minHeight: 30)
    }
}

// MARK: - Menu

struct SignZSettingsMenu<Value: Hashable>: View {
    let title: String
    let icon: String

    @Binding var selection: Value

    let values: [Value]
    let label: (Value) -> String

    var body: some View {
        Menu {
            ForEach(values, id: \.self) { value in
                Button {
                    selection = value
                } label: {
                    if selection == value {
                        Label(
                            label(value),
                            systemImage: "checkmark"
                        )
                    } else {
                        Text(label(value))
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                SignZSettingsLabel(
                    title: title,
                    icon: icon
                )

                Spacer(minLength: 0)

                Text(label(selection))
                    .font(
                        .system(size: 10, weight: .semibold)
                    )
                    .lineLimit(1)

                Image(
                    systemName: "chevron.up.chevron.down"
                )
                .font(
                    .system(size: 8, weight: .semibold)
                )
            }
            .foregroundStyle(SignZSettingsStyle.blue)
            .frame(minHeight: 30)
            .contentShape(Rectangle())
        }
    }
}

// MARK: - Divider

struct SignZSettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.09))
            .frame(height: 0.5)
    }
}
