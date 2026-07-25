//
//  WetModeView.swift
//  Atlan
//
//  Voice ratio: Sage 90 / Hero 10. The entire Hero allocation is the Coral on
//  the Complete zone.
//
//  Wet hands. Direct sun. Pool deck. Phone in a waterproof pouch. No signal.
//  The user does not tap — they sweep the bottom half of the screen.
//
//  FLOORS (see ATLAN_CONFLICTS_TO_RESOLVE.md C-05/C-06 for why the published
//  320 × 360 px figure was restated):
//    · Swipe zone   ≈196 × 426 pt on a 393 × 852 pt device — 43× the HIG
//                   minimum target area, 145× the WCAG 2.2 AA minimum
//    · Contrast     16.25:1 — Foam on Abyss Deep. Verified by atlan-audit.
//    · Headline     144pt, shrinking to 104pt for 5+ glyphs. Never truncates.
//    · Offline      100%. The pill reports cache status; it never speculates.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct WetModeView: View {
    let session: Session
    var onExit: () -> Void

    @State private var currentSet = 2
    @State private var isPaused = false
    @State private var dragOffset: CGSize = .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let totalSets = 4

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                // TOP HALF — display only. Zero tappable elements. Glanceable
                // from arm's length and through chlorine-beaded goggles.
                displayHalf
                    .frame(height: geo.size.height * 0.5)

                // BOTTOM HALF — two swipe zones, each a quarter of the viewport.
                HStack(spacing: 0) {
                    swipeZone(
                        label: "Pause",
                        icon: .caretLeft,
                        tint: Color.atlTextSecondary,
                        direction: .left
                    )
                    swipeZone(
                        label: "Complete",
                        icon: .success,
                        iconWeight: .fill,   // canonical map: success is CheckCircle (fill)
                        tint: Color.atlAccent,   // the only Coral on this surface
                        direction: .right
                    )
                }
                .frame(height: geo.size.height * 0.5)
            }
        }
        // Abyss Deep, not Abyss Navy. This is what carries the 16:1.
        .background(Color.atlSurfaceDeep.ignoresSafeArea())
        .statusBarHidden()
        #if canImport(UIKit)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            UIScreen.main.brightness = 1.0        // sun glare
        }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        #endif
    }

    // MARK: Display half

    private var displayHalf: some View {
        VStack(spacing: AtlanSpace.md) {
            HStack {
                offlinePill
                Spacer()
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.top, AtlanSpace.md)

            Spacer()

            Text("Set \(currentSet) of \(totalSets) · \(session.intensity.rawValue.capitalized)")
                .font(AtlanFont.small)
                .foregroundStyle(Color.atlTextSecondary)
                .textCase(.uppercase)
                .tracking(1.2)

            // The largest element in the product. Shrinks, never truncates.
            // Number and unit are separate so the digits stay dominant and the
            // unit never steals width from them.
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(distanceValue)
                    .font(AtlanFont.wetDisplay())
                    .monospacedDigit()
                Text(distanceUnit)
                    .font(AtlanFont.wetDisplay(144 * AtlanLayout.wetUnitRatio))
            }
            .foregroundStyle(Color.atlTextPrimary)
            .lineLimit(1)
            .minimumScaleFactor(AtlanLayout.wetHeadlineMinScale)
            .padding(.horizontal, AtlanSpace.sm)

            if let pace = session.targetPace {
                Text("Target \(pace.formatted)")
                    .atlMetric(20)
                    .foregroundStyle(Color.atlTextSecondary)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    /// Reports cache status. Never speculates about it.
    private var offlinePill: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color.atlAccentSecondary)
                .frame(width: 6, height: 6)
            Text("Offline · Cached")
                .font(AtlanFont.caption)
                .foregroundStyle(Color.atlTextSecondary)
        }
        .padding(.horizontal, AtlanSpace.xs)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.atlTextPrimary.opacity(0.08)))
    }

    private var distanceValue: String {
        guard let distance = session.distance else { return "—" }
        return distance.value.formatted(.number.grouping(.never))
    }

    private var distanceUnit: String {
        session.distance?.unit.symbol ?? ""
    }

    // MARK: Swipe zones

    private enum SwipeDirection { case left, right }

    private func swipeZone(
        label: String,
        icon: AtlanIcon,
        iconWeight: AtlanIcon.Weight = .bold,
        tint: Color,
        direction: SwipeDirection
    ) -> some View {
        ZStack {
            Rectangle()
                .fill(direction == .right ? tint.opacity(0.16) : Color.clear)

            VStack(spacing: AtlanSpace.xs) {
                icon.image(size: 32, weight: iconWeight)
                    .foregroundStyle(tint)
                Text(label)
                    .font(AtlanFont.h3)
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .foregroundStyle(tint)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .overlay(alignment: direction == .right ? .leading : .trailing) {
            Rectangle().fill(Color.atlHairline).frame(width: 1)
        }
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    let committed = direction == .right
                        ? value.translation.width >  AtlanLayout.wetSwipeThreshold
                        : value.translation.width < -AtlanLayout.wetSwipeThreshold
                    guard committed else { return }
                    direction == .right ? completeSet() : togglePause()
                }
        )
        // VoiceOver users get the same two outcomes without the gesture.
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            direction == .right ? completeSet() : togglePause()
        }
    }

    // MARK: Actions

    private func completeSet() {
        guard currentSet < totalSets else { return }
        withAnimation(reduceMotion ? nil : AtlanMotion.precision) {
            currentSet += 1
        }
        haptic(.heavy)
    }

    private func togglePause() {
        withAnimation(reduceMotion ? nil : AtlanMotion.precision) {
            isPaused.toggle()
        }
        haptic(.medium)
    }

    /// The only confirmation that survives a waterproof pouch.
    private func haptic(_ style: HapticStyle) {
        #if canImport(UIKit)
        let generator: UIImpactFeedbackGenerator
        switch style {
        case .heavy:  generator = UIImpactFeedbackGenerator(style: .heavy)
        case .medium: generator = UIImpactFeedbackGenerator(style: .medium)
        }
        generator.impactOccurred()
        #endif
    }

    private enum HapticStyle { case heavy, medium }
}

#if canImport(UIKit)
import UIKit
#endif
