//
//  AtlanLargeText.swift
//  AtlanDesign
//
//  Layouts that hold up at the accessibility text sizes: a fixed screen that
//  scrolls once its text outgrows it, and a row that becomes a column.
//

import SwiftUI
import AtlanFoundation

/// A row at ordinary text sizes and a column at the accessibility sizes, where
/// side-by-side text has no width left to be read in.
public struct AtlanAdaptiveRow<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    private let alignment: VerticalAlignment
    private let spacing: Double
    private let content: Content

    public init(
        alignment: VerticalAlignment = .center,
        spacing: Double = AtlanSpace.xs,
        @ViewBuilder content: () -> Content
    ) {
        self.alignment = alignment
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content }
    }
}

public extension View {
    /// Fills the screen while the content fits, so spacers still push the
    /// button to the bottom, and scrolls when it does not.
    func atlScrollsWhenTall() -> some View {
        GeometryReader { geo in
            ScrollView {
                self.frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .topLeading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// One line normally. At the accessibility sizes the text wraps instead of
    /// being cut off.
    func atlSingleLine(minimumScale: Double = 1) -> some View {
        modifier(AtlanSingleLine(minimumScale: minimumScale))
    }
}

private struct AtlanSingleLine: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    let minimumScale: Double

    func body(content: Content) -> some View {
        content
            .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
            .minimumScaleFactor(typeSize.isAccessibilitySize ? 1 : minimumScale)
    }
}
