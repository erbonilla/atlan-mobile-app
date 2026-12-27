//
//  AtlanButton.swift
//  AtlanDesign
//
//  Coral Spark = primary action. Teal = secondary. Never the same weight.
//  At most ONE primary button per screen.
//
//  Foreground colors come from `AtlanFill` and cannot be overridden by the
//  call site — white-on-coral failed WCAG AA at 2.85:1 (C-01).
//

import SwiftUI
import AtlanFoundation

public struct AtlanButton: View {
    public enum Style: Sendable {
        case primary, secondary, outline, ghost

        var fill: AtlanFill {
            switch self {
            case .primary:   .primary
            case .secondary: .secondary
            case .outline:   .outline
            case .ghost:     .ghost
            }
        }
    }

    private let title: String
    private let style: Style
    private let icon: AtlanIcon?
    private let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    public init(
        _ title: String,
        style: Style = .primary,
        icon: AtlanIcon? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.icon = icon
        self.action = action
    }

    /// Disabled is a distinct pairing, not a faded enabled one.
    private var fill: AtlanFill {
        isEnabled ? style.fill : .disabled
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: AtlanSpace.xs) {
                Text(title)
                    .font(AtlanFont.button)
                    .fontWeight(.bold)
                    .textCase(.uppercase)
                    .tracking(0.6)
                if let icon {
                    // Phosphor glyph, never a unicode arrow — see C-17c.
                    icon.image(size: 16, weight: .bold)
                }
            }
        }
        .buttonStyle(AtlanPressStyle(fill: fill, isOutlined: style == .outline, isEnabled: isEnabled))
    }
}

/// The pressed state comes from the button itself. A drag gesture that tracked
/// it by hand was never told when a scroll took the touch over, so a button
/// brushed while scrolling could stay drawn as pressed.
private struct AtlanPressStyle: ButtonStyle {
    let fill: AtlanFill
    let isOutlined: Bool
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed

        configuration.label
            .foregroundStyle(fill.foreground)
            .multilineTextAlignment(.center)
            .padding(.horizontal, AtlanSpace.md)
            // Room for a second line at large text sizes. One line stays 48pt.
            .padding(.vertical, AtlanSpace.xs)
            .frame(maxWidth: .infinity, minHeight: AtlanLayout.touchTargetMin)
            // A ghost or outline fill is clear, and clear does not take taps.
            .contentShape(Rectangle())
            .background {
                RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                    .fill(isPressed ? fill.pressedBackground : fill.background)
            }
            .overlay {
                if isOutlined, isEnabled {
                    RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                        .strokeBorder(Color.atlAccentSecondary, lineWidth: 1.5)
                }
            }
            // Press lifts and lands. It never scales below 1.0.
            // A disabled control does not lift and does not cast a shadow —
            // elevation is what says "pressable".
            .offset(y: isEnabled && !isPressed ? AtlanMotion.pressOffset : 0)
            .atlShadow(isEnabled ? (isPressed ? .sm : .md) : .sm)
            .atlAnimation(AtlanMotion.precision, value: isPressed)
    }
}

// MARK: - Previews

#Preview("Buttons") {
    VStack(spacing: AtlanSpace.md) {
        AtlanButton("Start session", style: .primary, icon: .caretRight) {}
        AtlanButton("Learn more", style: .secondary) {}
        AtlanButton("Skip today", style: .outline) {}
        AtlanButton("Not now", style: .ghost) {}
    }
    .padding(AtlanSpace.lg)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.atlBackground)
}
