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

    @State private var isPressed = false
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
            .foregroundStyle(fill.foreground)
            .padding(.horizontal, AtlanSpace.md)
            .frame(maxWidth: .infinity, minHeight: AtlanLayout.touchTargetMin)
            // A ghost or outline fill is clear, and clear does not take taps.
            .contentShape(Rectangle())
            .background {
                RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                    .fill(isPressed ? fill.pressedBackground : fill.background)
            }
            .overlay {
                if style == .outline, isEnabled {
                    RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                        .strokeBorder(Color.atlAccentSecondary, lineWidth: 1.5)
                }
            }
            // Press lifts and lands. It never scales below 1.0.
            // A disabled control does not lift and does not cast a shadow —
            // elevation is what says "pressable".
            .offset(y: isEnabled && !isPressed ? AtlanMotion.pressOffset : 0)
            .atlShadow(isEnabled ? (isPressed ? .sm : .md) : .sm)
        }
        .buttonStyle(.plain)
        .atlAnimation(AtlanMotion.precision, value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .accessibilityAddTraits(.isButton)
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
