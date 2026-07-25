//
//  RootView.swift
//  Atlan
//
//  Three roots, reached by gesture — not a six-tab bar.
//
//  The case study rejected calendar-first, programs-first, and metrics-first
//  IAs. What survived is moment-first. Six tabs is six decisions on landing;
//  a horizontal page gesture between three roots costs zero persistent chrome
//  and leaves Today at 100% of the first screen.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct RootView: View {
    @State private var root: Root = .today
    @State private var wetModeSession: Session?
    @State private var swapProposal: AdaptationProposal?
    @State private var week = TodayModel().week
    private let engine = StubAdaptationEngine()

    enum Root: Int, CaseIterable, Identifiable {
        case plan, today, you
        var id: Int { rawValue }
    }

    var body: some View {
        // Debug entry point for surfaces that sit behind a gesture or a
        // notification. Launch with:
        //   xcrun simctl launch <udid> com.atlanperformance.atlan -atlanDebugSurface wetMode
        // DEBUG-only, so it cannot reach a shipped build.
        #if DEBUG
        if CommandLine.arguments.contains("wetMode") {
            return AnyView(WetModeView(session: TodayModel().week.sessions[0]) {})
        }
        // Both Why states: a sourced explanation, and the enforcement path when
        // no verified source exists.
        if CommandLine.arguments.contains("onboarding") {
            return AnyView(OnboardingView { _ in })
        }
        // Spanish paths exist so long ES strings can be eyeballed: they must
        // flow to another line, never shrink the type.
        if CommandLine.arguments.contains("onboardingES") {
            return AnyView(OnboardingView(startingIn: .spanish) { _ in })
        }
        if CommandLine.arguments.contains("onboardingCalibrationES") {
            return AnyView(OnboardingView(startingIn: .spanish, at: .calibration) { _ in })
        }
        if CommandLine.arguments.contains("onboardingTunedES") {
            return AnyView(OnboardingView(startingIn: .spanish, at: .tuned) { _ in })
        }
        if CommandLine.arguments.contains("swapSheet") {
            let model = TodayModel()
            if let proposal = StubAdaptationEngine().propose(
                for: model.week.sessions[0], in: model.week, reason: .timeConstrained
            ) {
                return AnyView(
                    Color.atlBackground.ignoresSafeArea()
                        .sheet(isPresented: .constant(true)) {
                            SessionSwapperView(proposal: proposal) { _ in }
                        }
                )
            }
        }
        if CommandLine.arguments.contains("whySourced") {
            return AnyView(WhySheetView(rationaleKey: "why.threshold"))
        }
        if CommandLine.arguments.contains("whyUnsourced") {
            return AnyView(WhySheetView(rationaleKey: "why.metric.recovery"))
        }
        if CommandLine.arguments.contains("sessionDetail") {
            return AnyView(
                NavigationStack {
                    SessionDetailView(session: TodayModel().week.sessions[0]) { _ in }
                }
                .tint(Color.atlAccentSecondary)
            )
        }
        #endif
        return AnyView(mainContent)
    }

    private var mainContent: some View {
        TabView(selection: $root) {
            PlanView().tag(Root.plan)
            TodayView(onStartSession: { wetModeSession = $0 }).tag(Root.today)
            YouView().tag(Root.you)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Color.atlBackground.ignoresSafeArea())
        .overlay(alignment: .bottom) { rootIndicator }
        // Wet Mode is a surface, not a screen — it takes the whole device and
        // offers no incidental way out.
        .fullScreenCover(item: $wetModeSession) { session in
            WetModeView(session: session) { wetModeSession = nil }
        }
        // The Swapper arrives; it is not navigated to.
        .sheet(item: $swapProposal) { proposal in
            SessionSwapperView(proposal: proposal) { outcome in
                apply(outcome, replacing: proposal.original)
            }
        }
        .task {
            await SwapNotifications.shared.requestAuthorization()
            #if DEBUG
            // -atlanDebugSurface swapNotification schedules a real notification
            // so the interactive actions can be exercised on the lock screen.
            if CommandLine.arguments.contains("swapNotification"),
               let proposal = engine.propose(
                   for: week.sessions[0], in: week, reason: .timeConstrained
               ) {
                await SwapNotifications.shared.schedule(proposal, after: 5)
            }
            #endif
            // A lock-screen action and the in-app sheet converge here.
            SwapNotifications.shared.onOutcome = { outcome, proposal in
                if case .deferred = outcome {
                    // Show the proposal rather than deciding for the athlete.
                    swapProposal = proposal
                } else {
                    swapProposal = nil
                    apply(outcome, replacing: proposal.original)
                }
            }
        }
    }

    /// Silent recalc. The week rebalances; nothing is announced, nothing turns
    /// red, and no catch-up session is injected.
    private func apply(_ outcome: SwapOutcome, replacing original: Session) {
        week = engine.rebalance(week, after: outcome, replacing: original)
    }

    /// Three quiet marks. Position, not labels — labels would reintroduce the
    /// tab bar this IA deliberately removed.
    private var rootIndicator: some View {
        HStack(spacing: AtlanSpace.xs) {
            ForEach(Root.allCases) { candidate in
                Capsule()
                    .fill(candidate == root ? Color.atlAccentSecondary : Color.atlHairlineStrong)
                    .frame(width: candidate == root ? 20 : 6, height: 3)
            }
        }
        .padding(.bottom, AtlanSpace.sm)
        .atlAnimation(AtlanMotion.liquid, value: root)
        .accessibilityHidden(true)
    }
}

// MARK: - Placeholder roots
//
// Phase 2 work. Stubbed so the shell is navigable end-to-end from day one.

struct PlanView: View {
    var body: some View {
        ScaffoldPlaceholder(
            eyebrow: "Plan",
            title: "The week, as an arc",
            note: "Weekly arc → block view → session detail. Missed sessions are absorbed into the curve, never marked."
        )
    }
}

struct YouView: View {
    var body: some View {
        ScaffoldPlaceholder(
            eyebrow: "You",
            title: "Coach, history, settings",
            note: "Coach inbox (async, relocated off the dashboard), session history with opt-in analytics, language, notifications, re-runnable calibration."
        )
    }
}

/// Clearly-labelled scaffold. Not a real surface yet — and it says so, rather
/// than pretending with lorem ipsum.
struct ScaffoldPlaceholder: View {
    let eyebrow: String
    let title: String
    let note: String

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            Text(eyebrow).atlEyebrow()
            Text(title).atlHeading(AtlanFont.h2)
            Text(note).atlSecondary()
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AtlanSpace.md)
        .background(Color.atlBackground)
    }
}
