//
//  AtlanTabBar.swift
//  AtlanDesign
//
//  Bottom navigation. FOUR destinations, hard-capped.
//
//  The design system's objection was never to a tab bar as such — it was to
//  *six* tabs, "six decisions on landing". The roots existed before this
//  component did: the page gesture was navigating between them with nothing but
//  dots to say so. Labelling them costs one row of chrome and removes the
//  requirement that the athlete discover a gesture.
//
//  The cap moved from three to four when Settings became a root of its own.
//  The old "You" was a folder — coach, history, settings — and folders are how a
//  four-tab bar becomes a six-tab bar one merge at a time. Splitting it names
//  what is actually in there and stops at four, which is where it stays: the
//  `assert` is the review gate, in code, and a fifth has to be argued for.
//
//  Not on the bar, deliberately: a start-session button (Today owns the single
//  Coral CTA), a coach badge (notification counts are outside the element
//  budget), and any modal surface — Wet Mode and the Swapper are surfaces that
//  take the whole screen, and a nav bar under them would offer a way to wander
//  off mid-set.
//

import SwiftUI
import AtlanFoundation

public struct AtlanTabItem<ID: Hashable & Sendable>: Identifiable, Sendable {
    public let id: ID
    public let title: String
    public let icon: AtlanIcon

    public init(id: ID, title: String, icon: AtlanIcon) {
        self.id = id
        self.title = title
        self.icon = icon
    }
}

public struct AtlanTabBar<ID: Hashable & Sendable>: View {
    private let items: [AtlanTabItem<ID>]
    @Binding private var selection: ID

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(items: [AtlanTabItem<ID>], selection: Binding<ID>) {
        assert(items.count <= 4, "The IA allows four roots. A fifth is a design decision, not a code change.")
        self.items = items
        self._selection = selection
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                tab(item)
            }
        }
        .padding(.top, AtlanSpace.xs)
        .frame(maxWidth: .infinity)
        // Nav is the `strong` glass variant — 85% + 24pt blur — so content
        // scrolling beneath stays legible through it rather than muddying it.
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Rectangle().fill(AtlanPalette.abyssNavy.opacity(0.85)))
                .overlay(alignment: .top) {
                    Rectangle().fill(Color.atlHairline).frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
        }
    }

    private func tab(_ item: AtlanTabItem<ID>) -> some View {
        let isSelected = item.id == selection

        return Button {
            guard !isSelected else { return }
            selection = item.id
        } label: {
            VStack(spacing: 4) {
                // Fill at the selected end of the weight ladder, regular
                // otherwise: weight is the second channel, so selection never
                // rests on hue alone.
                item.icon.image(size: 24, weight: isSelected ? .fill : .regular)
                    .foregroundStyle(isSelected ? Color.atlAccentSecondary : Color.atlTextMuted)

                Text(item.title)
                    .font(AtlanFont.tabTitle)
                    .textCase(.uppercase)
                    .tracking(0.8)
                    .foregroundStyle(isSelected ? Color.atlTextPrimary : Color.atlTextMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                // The third channel: a mark under the active tab, in the same
                // Teal the page indicator used to carry on its own.
                Capsule()
                    .fill(isSelected ? Color.atlAccentSecondary : .clear)
                    .frame(width: 16, height: 2)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: AtlanLayout.touchTargetMin)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .atlAnimation(AtlanMotion.precision, value: isSelected)
        .accessibilityLabel(item.title)
        .accessibilityShowsLargeContentViewer {
            item.icon.image(size: 24, weight: .fill)
            Text(item.title)
        }
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

// MARK: - Preview

#Preview("Tab bar") {
    struct Harness: View {
        @State private var selection = 1
        var body: some View {
            VStack {
                Spacer()
                AtlanTabBar(
                    items: [
                        AtlanTabItem(id: 0, title: "Plan",     icon: .structuredDiscipline),
                        AtlanTabItem(id: 1, title: "Today",    icon: .home),
                        AtlanTabItem(id: 2, title: "History",  icon: .history),
                        AtlanTabItem(id: 3, title: "Settings", icon: .settings),
                    ],
                    selection: $selection
                )
            }
            .background(Color.atlBackground)
        }
    }
    return Harness()
}
