//
//  RootView.swift
//  Atlan
//
//  Four roots — swipe between them, or tap the bar. Not a six-tab bar.
//
//  The case study rejected calendar-first, programs-first, and metrics-first
//  IAs. What survived is moment-first, and that is unchanged: Today is still
//  the landing root and still owns the whole first screen above the bar.
//
//  What changed is that the roots are now *labelled*. The original argument —
//  "six tabs is six decisions on landing" — is an argument against six, not
//  against a bar. Dots at the bottom of the screen told the athlete there were
//  other places to be without saying what they were, and the gesture that
//  reached them was undiscoverable and unavailable to anyone driving the app
//  with VoiceOver or Switch Control.
//
//  "You" is gone, split into History and Settings. It was a folder — coach,
//  history, settings, calibration — and a folder in a nav bar is a promise to
//  grow into six tabs later. Settings in particular is the thing an athlete
//  reaches for mid-annoyance, and burying it two taps deep inside a root named
//  after them served nobody. `AtlanTabBar` caps the count at four.
//
//  FIRST RUN lands on onboarding, not on Today. Language → Welcome →
//  Calibration → Tuned, then the app. It was built and never wired in, so every
//  launch opened on a Coral "Start session" for a plan the athlete had not been
//  introduced to yet.
//
//  The page gesture is kept. Both routes drive the same selection.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct RootView: View {
    @State private var root: Root = .home
    @State private var wetModeSession: Session?
    @State private var swapProposal: AdaptationProposal?
    @State private var store = TrainingStore.shared
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let engine = StubAdaptationEngine()

    /// Set by the last step of onboarding. Until it is, onboarding *is* the app.
    @AppStorage(AtlanDefaults.onboardingCompleted) private var onboarded = false
    @AppStorage(AtlanDefaults.language) private var languageCode = AtlanLanguage.english.rawValue

    /// Read fresh on every redraw, so a change in Settings reaches every root
    /// on the next tab switch or re-render — no separate propagation needed.
    private var language: AtlanLanguage { AtlanLanguage(rawValue: languageCode) ?? .english }

    /// Declaration order is bar order, left to right, and it is also the page
    /// order of the swipe. Home leads: it is the launch destination, and a
    /// landing root sitting second reads as a detour from wherever the first
    /// tab is.
    enum Root: Int, CaseIterable, Identifiable {
        case home, plan, history, settings
        var id: Int { rawValue }

        func title(_ language: AtlanLanguage) -> String {
            let pair: Bilingual = switch self {
            case .home:     Bilingual("Home", "Inicio")
            case .plan:     Bilingual("Plan", "Plan")
            case .history:  Bilingual("History", "Historial")
            case .settings: Bilingual("Settings", "Ajustes")
            }
            return pair(language)
        }

        /// The week is Structured Discipline and the moment is Home, both
        /// straight off the canonical map. History and Settings post-date the
        /// map and take its closest-Phosphor-match rule.
        var icon: AtlanIcon {
            switch self {
            case .home:     .home
            case .plan:     .structuredDiscipline
            case .history:  .history
            case .settings: .settings
            }
        }
    }

    // Debug entry points live in DebugSurfaces.swift and are selected in
    // AtlanApp, so this view is the real app and nothing else.
    var body: some View {
        if onboarded {
            app
        } else {
            // Not a sheet over Today, and not skippable: the athlete has not
            // chosen a language yet, so there is no correct copy to show behind
            // it. Onboarding is the app until it finishes.
            OnboardingView { language in
                languageCode = language.rawValue
                withAnimation(reduceMotion ? nil : AtlanMotion.liquid) { onboarded = true }
            }
        }
    }

    private var app: some View {
        TabView(selection: $root) {
            // `TodayView` keeps its name: the *screen* is still the moment-first
            // dashboard the case study specifies, and "Today · Pool" is still
            // what its session card says. Only the bar label is Home, because
            // that is what a landing root is called in a nav bar.
            TodayView(
                language: language, week: store.week,
                onStartSession: { wetModeSession = $0 },
                onClassDone: { store.record(.completed, for: $0) }
            ).tag(Root.home)
            PlanView(
                language: language, week: store.week, choice: store.log.clubChoice,
                onStartSession: { wetModeSession = $0 },
                onClassDone: { store.record(.completed, for: $0) },
                onChooseClasses: { store.choose($0) }
            ).tag(Root.plan)
            HistoryView(
                language: language, week: store.week, pastWeeks: store.log.recordedPastWeeks
            ).tag(Root.history)
            SettingsView().tag(Root.settings)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Color.atlBackground.ignoresSafeArea())
        // safeAreaInset rather than an overlay: the roots' scroll views inherit
        // the inset, so nothing ends its content underneath the bar and no
        // screen has to hard-code the bar's height.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            AtlanTabBar(items: tabItems, selection: $root)
                .atlAnimation(AtlanMotion.liquid, value: root)
        }
        // Wet Mode is a surface, not a screen — it takes the whole device and
        // offers no incidental way out.
        .fullScreenCover(item: $wetModeSession) { session in
            WetModeView(
                session: session,
                language: language,
                onFinish: { record($0, for: session) },
                onExit: { summary in
                    record(summary, for: session)
                    wetModeSession = nil
                }
            )
        }
        // The Swapper arrives; it is not navigated to.
        .sheet(item: $swapProposal) { proposal in
            SessionSwapperView(proposal: proposal, language: language) { outcome in
                apply(outcome, replacing: proposal.original)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.refresh() }
        }
        .task {
            // Permission is not asked for at launch. Nothing outside this debug
            // path sends a notification yet, and iOS shows its prompt only
            // once: ask when the athlete turns on a reminder that works.
            #if DEBUG
            // -atlanDebugSurface swapNotification schedules a real notification
            // so the interactive actions can be exercised on the lock screen.
            if CommandLine.arguments.contains("swapNotification"),
               let first = store.week.sessions.first,
               let proposal = engine.propose(for: first, in: store.week, reason: .timeConstrained) {
                await SwapNotifications.shared.requestAuthorization()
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
        store.replaceWeek(with: engine.rebalance(store.week, after: outcome, replacing: original))
    }

    /// Folds a finished run back into the week. A nil summary means the athlete
    /// closed Wet Mode without starting — there is nothing to record, and the
    /// session stays planned rather than being marked for having been looked at.
    private func record(_ summary: SessionRunSummary?, for session: Session) {
        guard let summary else { return }
        store.record(summary, for: session)
    }

    private var tabItems: [AtlanTabItem<Root>] {
        Root.allCases.map { AtlanTabItem(id: $0, title: $0.title(language), icon: $0.icon) }
    }
}
