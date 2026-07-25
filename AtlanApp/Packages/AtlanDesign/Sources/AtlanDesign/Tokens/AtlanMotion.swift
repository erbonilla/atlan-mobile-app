//
//  AtlanMotion.swift
//  AtlanDesign
//
//  "Liquid Precision" — two motion personalities, NEVER mixed on one element.
//  No springs that overshoot. No bounce. Buttons "land," they don't click.
//

import SwiftUI
import AtlanFoundation

public enum AtlanMotion {

    /// Organic, flowing. Sheet presentation, page transitions, card lifts,
    /// the weekly arc drawing itself.
    public static let liquid = Animation.timingCurve(0.25, 0.46, 0.45, 0.94, duration: 0.6)

    /// Mechanical, snappy. Button press, set completion, metric counters,
    /// data updates.
    public static let precision = Animation.timingCurve(0.4, 0, 0.2, 1, duration: 0.2)

    /// Quick press feedback — the -2pt lift.
    public static let feedback = Animation.easeOut(duration: 0.3)

    /// Press displacement. Press returns to rest; it never scales below 1.0.
    public static let pressOffset: CGFloat = -2
}

// MARK: - Reduce Motion

/// Resolves an Atlan animation against the Reduce Motion setting so no call
/// site can forget to check. Use `.atlAnimation(_:value:)` rather than
/// `.animation(_:value:)` anywhere in the app.
public extension View {
    func atlAnimation<V: Equatable>(_ animation: Animation, value: V) -> some View {
        modifier(AtlanAnimationModifier(animation: animation, value: value))
    }
}

private struct AtlanAnimationModifier<V: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation
    let value: V

    func body(content: Content) -> some View {
        content.animation(reduceMotion ? nil : animation, value: value)
    }
}
