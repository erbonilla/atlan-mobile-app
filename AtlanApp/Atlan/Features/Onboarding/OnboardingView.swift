//
//  OnboardingView.swift
//  Atlan
//
//  Four screens, two minutes, no defaults assumed.
//
//    01 Language     — no locale auto-pick, no flags, neither pre-highlighted
//    02 Welcome      — Sage 45 / Hero 55, the only Hero-leading surface
//    03 Calibration  — four questions, three options, no scoring
//    04 Tuned        — the inferred settings, shown back and adjustable
//
//  Parity is structural, not cosmetic: type tokens, control heights, and
//  spacing are language-invariant. Long Spanish strings flow to a second line;
//  they never shrink the type. Nothing here branches layout on language.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct OnboardingView: View {
    /// Fires with the athlete's language once the flow completes.
    var onFinish: (AtlanLanguage) -> Void

    /// Starts the flow part-way in. Two real callers: debug entry points that
    /// jump into a language path to review its typography, and Settings →
    /// Re-run calibration, which reopens this component at `.calibration`
    /// rather than growing a second copy of those four questions.
    /// First run always starts at `.language` with no language chosen.
    init(
        startingIn language: AtlanLanguage? = nil,
        at step: Step? = nil,
        onFinish: @escaping (AtlanLanguage) -> Void
    ) {
        self.onFinish = onFinish
        _language = State(initialValue: language)
        let initial = step ?? (language == nil ? .language : .welcome)
        _step = State(initialValue: initial)
        // Where this flow was opened, not necessarily `.language`. Settings →
        // "Re-run calibration" opens straight at `.calibration`, and back
        // should stop there rather than walking the athlete into Welcome or
        // Language — those belong to first run only.
        _minStep = State(initialValue: initial)
    }

    @State private var step: Step
    @State private var minStep: Step
    @State private var language: AtlanLanguage?
    @State private var answers: [UUID: Int] = [:]

    enum Step: Int, CaseIterable { case language, welcome, calibration, tuned }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            progress
            Group {
                switch step {
                case .language:    LanguageStep(selection: $language, onPick: advance)
                case .welcome:     WelcomeStep(language: resolved, onBegin: advance)
                case .calibration: CalibrationStep(language: resolved, answers: $answers, onDone: advance)
                case .tuned:       TunedStep(
                    language: resolved,
                    notificationAnswer: answers[OnboardingCopy.notificationQuestion.id]
                ) { onFinish(resolved) }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .background(Color.atlBackground.ignoresSafeArea())
        .atlAnimation(AtlanMotion.liquid, value: step)
    }

    /// Before a choice is made there is no language to render in — but the
    /// language step shows both prompts anyway, so nothing is ever presented
    /// in a tongue the athlete did not pick.
    private var resolved: AtlanLanguage { language ?? .english }

    private func advance() {
        guard let next = Step(rawValue: step.rawValue + 1) else { return }
        step = next
    }

    /// One step back — an answer picked in error, or a second look at the
    /// language choice, doesn't cost restarting the whole flow. Clamped to
    /// `minStep`: a flow re-entered mid-way (Settings → recalibrate) can't be
    /// backed out of into a first-run-only screen.
    private func goBack() {
        guard let previous = Step(rawValue: step.rawValue - 1),
              previous.rawValue >= minStep.rawValue else { return }
        step = previous
    }

    /// Four quiet marks. No "2 of 4" counter shouting progress at someone who
    /// has been in the app for thirty seconds. The back caret sits in a fixed
    /// slot to their left so the marks never shift position between steps.
    private var progress: some View {
        HStack(spacing: AtlanSpace.sm) {
            backButton
            HStack(spacing: 6) {
                ForEach(Step.allCases, id: \.rawValue) { candidate in
                    Capsule()
                        .fill(candidate.rawValue <= step.rawValue
                              ? Color.atlAccentSecondary : Color.atlHairlineStrong)
                        .frame(width: candidate == step ? 20 : 6, height: 3)
                }
            }
            .accessibilityHidden(true)
            Spacer()
        }
        .padding(.horizontal, AtlanSpace.md)
        .padding(.top, AtlanSpace.sm)
    }

    @ViewBuilder
    private var backButton: some View {
        if step.rawValue > minStep.rawValue {
            Button(action: goBack) {
                AtlanIcon.caretLeft.image(size: 16, weight: .bold)
                    .foregroundStyle(Color.atlTextSecondary)
                    .frame(width: AtlanLayout.touchTargetMin, height: AtlanLayout.touchTargetMin)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(OnboardingCopy.back(resolved))
        } else {
            // Reserves the same width so the progress marks don't jump left
            // on the one step that has nothing to go back to.
            Color.clear.frame(width: AtlanLayout.touchTargetMin, height: AtlanLayout.touchTargetMin)
        }
    }
}

// MARK: - 01 Language

private struct LanguageStep: View {
    @Binding var selection: AtlanLanguage?
    var onPick: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.lg) {
            // The first screen of the product, and the only place the mark is
            // given room. Larger here than anywhere else in the app.
            AtlanLogo(.mark, height: 72)

            // Both prompts, at equal weight. The screen cannot address the
            // athlete in one language before they have chosen one.
            // Equal weight means equal. An earlier pass dimmed the Spanish
            // prompt to 0.7, which made one language subordinate — the exact
            // thing this screen exists to refuse.
            VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                Text(OnboardingCopy.choosePromptEN).atlHeading(AtlanFont.h2)
                Text(OnboardingCopy.choosePromptES).atlHeading(AtlanFont.h2)
            }
            .fixedSize(horizontal: false, vertical: true)

            // Identical shape, identical type weight, neither pre-selected.
            // Both are secondary — picking a language is not a Coral moment.
            VStack(spacing: AtlanSpace.sm) {
                ForEach(AtlanLanguage.allCases) { candidate in
                    AtlanButton(candidate.endonym, style: .secondary) {
                        selection = candidate
                        onPick()
                    }
                }
            }

            Spacer()
        }
        .padding(AtlanSpace.md)
        .atlScrollsWhenTall()
    }
}

// MARK: - 02 Welcome  ·  Sage 45 / Hero 55

private struct WelcomeStep: View {
    let language: AtlanLanguage
    var onBegin: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.md) {
            // The Hero beat: a Coral eyebrow, once, briefly.
            Text(OnboardingCopy.welcomeEyebrow(language))
                .font(AtlanFont.eyebrow)
                .textCase(.uppercase)
                .tracking(0.96)
                .foregroundStyle(Color.atlAccent)

            Text(OnboardingCopy.welcomeTitle(language))
                .atlHeading(AtlanFont.h1)
                .fixedSize(horizontal: false, vertical: true)

            // Sage takes over by the second sentence.
            Text(OnboardingCopy.welcomeBody(language))
                .atlBody()
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            AtlanButton(OnboardingCopy.welcomeCTA(language), style: .primary, action: onBegin)
        }
        .padding(AtlanSpace.md)
        .atlScrollsWhenTall()
    }
}

// MARK: - 03 Calibration

private struct CalibrationStep: View {
    let language: AtlanLanguage
    @Binding var answers: [UUID: Int]
    var onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // The title scrolls with the questions: at large text sizes it
            // would otherwise be cut off and leave them no room.
            ScrollView {
                VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                    VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                        Text(OnboardingCopy.calibrationTitle(language)).atlHeading(AtlanFont.h2)
                        Text(OnboardingCopy.calibrationSubtitle(language)).atlSecondary()
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    ForEach(OnboardingCopy.questions) { question in
                        question_(question)
                    }
                }
                .padding(AtlanSpace.md)
            }

            // The footer sits over a scroll view, so it needs its own surface —
            // otherwise question text runs underneath the CTA.
            AtlanButton(OnboardingCopy.continueCTA(language), style: .primary, action: onDone)
                .padding(AtlanSpace.md)
                .disabled(answers.count < OnboardingCopy.questions.count)
                .background {
                    Color.atlBackground
                        .ignoresSafeArea()
                        .overlay(alignment: .top) {
                            Rectangle().fill(Color.atlHairline).frame(height: 1)
                        }
                }
        }
    }

    private func question_(_ question: OnboardingCopy.Question) -> some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            Text(question.prompt(language))
                .font(AtlanFont.body)
                .foregroundStyle(Color.atlTextPrimary)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                let picked = answers[question.id] == index
                Button {
                    answers[question.id] = index
                } label: {
                    HStack(alignment: .top, spacing: AtlanSpace.sm) {
                        // Selection is a filled mark, not a checkmark glyph —
                        // there is nothing to get right here.
                        Circle()
                            .strokeBorder(picked ? Color.atlAccentSecondary : Color.atlTextMuted,
                                          lineWidth: picked ? 6 : 1)
                            .frame(width: 18, height: 18)
                            .padding(.top, 2)
                        Text(option(language))
                            .font(AtlanFont.small)
                            .foregroundStyle(picked ? Color.atlTextPrimary : Color.atlTextSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(AtlanSpace.sm)
                    .frame(minHeight: AtlanLayout.touchTargetMin)
                    .background {
                        RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                            .fill(picked ? Color.atlAccentSecondary.opacity(0.10) : Color.atlSurface.opacity(0.5))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .atlAnimation(AtlanMotion.precision, value: picked)
                .accessibilityAddTraits(picked ? .isSelected : [])
            }
        }
    }
}

// MARK: - 04 Tuned

private struct TunedStep: View {
    let language: AtlanLanguage
    let notificationAnswer: Int?
    var onFinish: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.md) {
            VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                Text(OnboardingCopy.tunedTitle(language)).atlHeading(AtlanFont.h2)
                Text(OnboardingCopy.tunedSubtitle(language)).atlSecondary()
            }

            // No hidden personalization: the athlete sees what the calibration
            // did, and can change it.
            VStack(spacing: 1) {
                ForEach(Array(OnboardingCopy.settings(notificationAnswer: notificationAnswer).enumerated()), id: \.offset) { _, setting in
                    HStack(alignment: .top, spacing: AtlanSpace.sm) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(setting.label(language)).atlEyebrow()
                            Text(setting.detail(language))
                                .font(AtlanFont.small)
                                .foregroundStyle(Color.atlTextSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: AtlanSpace.xs)
                        Text(setting.state(language))
                            .font(AtlanFont.small)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.atlTextPrimary)
                    }
                    .padding(AtlanSpace.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.atlSurface.opacity(0.5))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous)
                    .strokeBorder(Color.atlHairline, lineWidth: 1)
            }

            Spacer()

            AtlanButton(OnboardingCopy.tunedCTA(language), style: .primary,
                        icon: .caretRight, action: onFinish)
        }
        .padding(AtlanSpace.md)
        .atlScrollsWhenTall()
    }
}
