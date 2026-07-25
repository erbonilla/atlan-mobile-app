//
//  AtlanGlass.swift
//  AtlanDesign
//
//  Glass is a deliberate metaphor for water — used with intent, never as
//  decoration alone. Always paired with the inset top highlight (the "glass lip").
//  Falls back to 95% opaque Abyss Navy under Reduce Transparency.
//

import SwiftUI
import AtlanFoundation

public struct AtlanGlassVariant: Sendable, Equatable {
    public let tint: Color
    public let opacity: Double

    /// Cards, sheets. 70% Abyss Navy + 16pt blur.
    public static let standard = AtlanGlassVariant(tint: AtlanPalette.abyssNavy, opacity: 0.70)
    /// Tooltips, dropdowns. 50% + 12pt.
    public static let subtle   = AtlanGlassVariant(tint: AtlanPalette.abyssNavy, opacity: 0.50)
    /// Nav, overlays. 85% + 24pt — see C-17a; the quick reference said 16pt.
    public static let strong   = AtlanGlassVariant(tint: AtlanPalette.abyssNavy, opacity: 0.85)
    /// Highlights. 25% Tide Teal + 12pt.
    public static let accent   = AtlanGlassVariant(tint: AtlanPalette.tideTeal, opacity: 0.25)
}

public struct AtlanGlass: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    let variant: AtlanGlassVariant
    let radius: CGFloat

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)

        content
            .background {
                shape
                    .fill(.ultraThinMaterial)
                    .overlay(shape.fill(variant.tint.opacity(reduceTransparency ? 0.95 : variant.opacity)))
            }
            .overlay {
                // The glass lip: inset 0 1px 0 rgba(236,247,248,0.10)
                shape.strokeBorder(
                    LinearGradient(
                        colors: [AtlanPalette.foam.opacity(0.10), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
            }
            .overlay { shape.strokeBorder(Color.atlHairline, lineWidth: 1) }
            .clipShape(shape)
    }
}

public extension View {
    func atlGlass(
        _ variant: AtlanGlassVariant = .standard,
        radius: Double = AtlanRadius.lg
    ) -> some View {
        modifier(AtlanGlass(variant: variant, radius: radius))
    }

    /// 3pt Coral Spark outline, 2pt offset. Every interactive element.
    /// Never removed.
    func atlFocusRing(_ isFocused: Bool) -> some View {
        overlay {
            RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                .strokeBorder(Color.atlAccent, lineWidth: isFocused ? 3 : 0)
                .padding(-2)
                .allowsHitTesting(false)
        }
    }

    /// Enforces the 48pt Atlan touch-target floor.
    func atlTouchTarget() -> some View {
        frame(
            minWidth: AtlanLayout.touchTargetMin,
            minHeight: AtlanLayout.touchTargetMin
        )
        .contentShape(Rectangle())
    }
}
