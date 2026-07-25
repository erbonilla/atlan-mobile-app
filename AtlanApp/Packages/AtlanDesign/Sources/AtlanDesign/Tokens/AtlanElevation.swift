//
//  AtlanElevation.swift
//  AtlanDesign
//
//  Two parallel shadow systems. Light surfaces get ascending soft drops;
//  dark surfaces get softer shadows plus teal-glow highlights, to suggest a
//  luminous ocean underbelly.
//

import SwiftUI
import AtlanFoundation

public struct AtlanShadow: Sendable, Equatable {
    public let color: Color
    public let radius: CGFloat
    public let y: CGFloat

    public static let sm = AtlanShadow(color: .black.opacity(0.05), radius: 2,  y: 1)
    public static let md = AtlanShadow(color: .black.opacity(0.12), radius: 12, y: 4)
    public static let lg = AtlanShadow(color: .black.opacity(0.20), radius: 32, y: 12)

    /// Hover/press accent on dark surfaces.
    public static let glowTeal  = AtlanShadow(color: AtlanPalette.tideTeal.opacity(0.25),   radius: 32, y: 8)
    public static let glowCoral = AtlanShadow(color: AtlanPalette.coralSpark.opacity(0.30), radius: 32, y: 8)
}

public extension View {
    func atlShadow(_ shadow: AtlanShadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.radius, x: 0, y: shadow.y)
    }
}
