//
//  AtlanLogo.swift
//  AtlanDesign
//
//  The brand mark, in the one place the app is allowed to draw it.
//
//  Two forms, and the choice between them is not stylistic:
//
//  · `.mark`     the real artwork — coral wordmark over the teal wave — vendored
//                from `assets/atlan_logo_bk.svg` as a vector asset. Multi-colour,
//                so it is NOT a template image and never takes a tint. Anything
//                that tinted it would be drawing a different logo.
//  · `.wordmark` type-only, "atlan" in Outfit with a Coral full stop.
//
//  THE MARK IS A STACKED LOCKUP, and that sets its floor. The word sits *above*
//  the wave, so it occupies roughly a third of whatever height the mark is given:
//  at 30pt — which looked reasonable in a header — "atlan" renders about 10pt
//  tall and reads as a smudge. `minimumHeight` is 60pt for that reason, and it
//  is a real floor, not a suggestion.
//
//  So: the mark where there is room to give it (onboarding, the app icon), the
//  wordmark in chrome (a header row alongside a date). That is the ordinary
//  badge-vs-wordmark split every brand kit makes, arrived at from the geometry
//  rather than from taste.
//
//  Outfit is the wordmark face and nothing else. The brand kit is explicit that
//  it is never used for body or headings, which is why this is the only
//  component that reaches for it.
//
//  The full stop is Coral and belongs to the type-only form. It is the
//  typographic echo of the mark's coral shield, not decoration — do not add it
//  alongside the artwork, where it reads as a stray dot.
//

import SwiftUI
import AtlanFoundation

public struct AtlanLogo: View {
    public enum Form: Sendable {
        /// The artwork. Stacked, so it needs real height — see `minimumHeight`.
        case mark
        /// Type only. Always available, no asset required.
        case wordmark
    }

    /// Below this the mark's own wordmark stops being readable. Asking for the
    /// mark smaller than this gets the type-only form instead, because an
    /// illegible logo is worse than a legible one in a different form.
    public static let minimumHeight: CGFloat = 60

    private let form: Form
    private let height: CGFloat

    public init(_ form: Form = .mark, height: CGFloat = 72) {
        self.form = form
        self.height = height
    }

    private var resolvedForm: Form {
        form == .mark && height < Self.minimumHeight ? .wordmark : form
    }

    public var body: some View {
        switch resolvedForm {
        case .mark:
            if let image = Self.markImage {
                image
                    .resizable()
                    .scaledToFit()
                    .frame(height: height)
                    .accessibilityLabel("Atlan")
            } else {
                // A missing asset degrades to type rather than to blank space,
                // the same rule the Phosphor glyphs follow.
                wordmark
            }
        case .wordmark:
            wordmark
        }
    }

    private var wordmark: some View {
        (
            Text("atlan").foregroundStyle(Color.atlTextPrimary)
            + Text(".").foregroundStyle(Color.atlAccent)
        )
        .font(AtlanFont.wordmark)
        .accessibilityLabel("Atlan")
    }

    /// Nil when the vendored asset is absent — checked once rather than per
    /// render, since it cannot change while the app is running.
    private static let markImage: Image? = {
        #if canImport(UIKit)
        guard let ui = UIImage(named: "atlan-mark") else { return nil }
        return Image(uiImage: ui)
        #else
        return nil
        #endif
    }()

    /// Whether the artwork is available. `AtlanFonts.verify()`-style reporting
    /// hangs off this.
    public static var hasMark: Bool { markImage != nil }
}

#if canImport(UIKit)
import UIKit
#endif

// MARK: - Preview

#Preview("Logo") {
    VStack(spacing: AtlanSpace.lg) {
        AtlanLogo(.mark, height: 96)
        AtlanLogo(.mark, height: 28)
        AtlanLogo(.wordmark)
    }
    .padding(AtlanSpace.lg)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.atlBackground)
}
