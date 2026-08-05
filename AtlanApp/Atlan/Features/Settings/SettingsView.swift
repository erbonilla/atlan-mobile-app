//
//  SettingsView.swift
//  Atlan
//
//  A root, not a folder. Voice ratio: Sage 100 / Hero 0 — there is no
//  productive gesture on this screen, so there is no Coral on it either.
//
//  Settings is where an athlete goes mid-annoyance: the 6 AM reminder fired on
//  a rest day, the notifications are too loud, the language is wrong. Making
//  that two taps deep inside a root named after them served nobody, which is
//  why it is a root now.
//
//  Every switch here states its consequence rather than its mechanism. "Session
//  reminders" says when it fires; it does not say "local notification".
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct SettingsView: View {
    @AppStorage(AtlanDefaults.language) private var languageCode = AtlanLanguage.english.rawValue
    @AppStorage(AtlanDefaults.notifyReminders) private var notifyReminders = true
    @AppStorage(AtlanDefaults.notifySwaps) private var notifySwaps = true
    @AppStorage(AtlanDefaults.notifyCoach) private var notifyCoach = true
    @AppStorage(AtlanDefaults.shareTrainingData) private var shareTrainingData = false

    // Defaults here must match `TrainingPreferences`, which is what actually
    // feeds the plan — @AppStorage's default only applies until first write.
    @AppStorage(AtlanDefaults.useZones) private var useZones = false
    @AppStorage(AtlanDefaults.swimThreshold) private var swimThreshold = 95
    @AppStorage(AtlanDefaults.runThreshold) private var runThreshold = 300
    @AppStorage(AtlanDefaults.defaultRest) private var defaultRest = 20
    @AppStorage(AtlanDefaults.autoAdvanceWork) private var autoAdvance = true

    @State private var recalibrating = false

    private var language: AtlanLanguage {
        AtlanLanguage(rawValue: languageCode) ?? .english
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                header

                section(Copy.language(language)) {
                    languagePicker
                    // Honest about the seam. Chrome across the app follows
                    // this choice; coach messages and session prescriptions
                    // stay in the language they were authored in until that
                    // content pipeline is itself bilingual.
                    Text(Copy.languageCaption(language))
                        .font(AtlanFont.caption)
                        .foregroundStyle(Color.atlTextMuted)
                        .padding(.horizontal, AtlanSpace.sm)
                }

                section(Copy.notifications(language)) {
                    toggle(
                        Copy.sessionReminders(language),
                        detail: Copy.sessionRemindersDetail(language),
                        isOn: $notifyReminders
                    )
                    toggle(
                        Copy.sessionSwapper(language),
                        detail: Copy.sessionSwapperDetail(language),
                        isOn: $notifySwaps
                    )
                    toggle(
                        Copy.coachReplies(language),
                        detail: Copy.coachRepliesDetail(language),
                        isOn: $notifyCoach
                    )
                }

                section(Copy.paceZones(language)) {
                    toggle(
                        Copy.useMyPaceZones(language),
                        detail: Copy.useMyPaceZonesDetail(language),
                        isOn: $useZones
                    )

                    if useZones {
                        stepper(
                            Copy.swimThreshold(language),
                            value: $swimThreshold,
                            step: 1,
                            range: 45...240,
                            format: { paceLabel($0, per: "100 m") }
                        )
                        stepper(
                            Copy.runThreshold(language),
                            value: $runThreshold,
                            step: 5,
                            range: 150...900,
                            format: { paceLabel($0, per: "km") }
                        )
                        // The multipliers are an estimate, and the screen says
                        // so. Presenting derived zones as physiology is the
                        // "dashboard lied" failure in miniature.
                        Text(Copy.zonesEstimateNote(language))
                            .font(AtlanFont.caption)
                            .foregroundStyle(Color.atlTextMuted)
                            .padding(.horizontal, AtlanSpace.sm)
                            .padding(.bottom, AtlanSpace.xs)
                    }
                }

                section(Copy.timing(language)) {
                    toggle(
                        Copy.advanceWhenClockRunsOut(language),
                        detail: Copy.advanceWhenClockRunsOutDetail(language),
                        isOn: $autoAdvance
                    )
                    stepper(
                        Copy.defaultRest(language),
                        value: $defaultRest,
                        step: 5,
                        range: 0...300,
                        format: { "\($0)s" }
                    )
                    Text(Copy.defaultRestNote(language))
                        .font(AtlanFont.caption)
                        .foregroundStyle(Color.atlTextMuted)
                        .padding(.horizontal, AtlanSpace.sm)
                        .padding(.bottom, AtlanSpace.xs)
                }

                section(Copy.training(language)) {
                    row(Copy.units(language), value: Copy.metric(language)) {
                        // Not a preference. No pool in the world is marked in
                        // feet, and a region-converted 1,000m swim rendered as
                        // "3,281 ft" is what this rule exists to prevent.
                        Text(Copy.unitsNote(language))
                            .font(AtlanFont.caption)
                            .foregroundStyle(Color.atlTextMuted)
                    }

                    Button {
                        recalibrating = true
                    } label: {
                        rowLabel(
                            Copy.reRunCalibration(language),
                            detail: Copy.reRunCalibrationDetail(language),
                            trailing: .caretRight
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(Copy.reRunCalibrationHint(language))
                }

                section(Copy.privacy(language)) {
                    toggle(
                        Copy.shareAnonymisedData(language),
                        detail: Copy.shareAnonymisedDataDetail(language),
                        isOn: $shareTrainingData
                    )
                }

                section(Copy.about(language)) {
                    row(Copy.version(language), value: Bundle.main.shortVersion)
                    row(Copy.offline(language), value: Copy.full(language)) {
                        Text(Copy.offlineNote(language))
                            .font(AtlanFont.caption)
                            .foregroundStyle(Color.atlTextMuted)
                    }
                }
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.bottom, AtlanSpace.xxl)
        }
        .background(Color.atlBackground.ignoresSafeArea())
        .fullScreenCover(isPresented: $recalibrating) {
            // The real onboarding component, opened at the calibration step —
            // not a copy of it. A second implementation would drift.
            OnboardingView(startingIn: language, at: .calibration) { chosen in
                languageCode = chosen.rawValue
                recalibrating = false
            }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(Copy.settings(language)).atlEyebrow()
            Text(Copy.howAtlanBehaves(language)).atlHeading(AtlanFont.h2)
        }
        .padding(.top, AtlanSpace.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Language

    private var languagePicker: some View {
        HStack(spacing: AtlanSpace.xs) {
            ForEach(AtlanLanguage.allCases) { candidate in
                let isSelected = candidate == language

                Button {
                    languageCode = candidate.rawValue
                } label: {
                    Text(candidate.endonym)
                        .font(AtlanFont.button)
                        .foregroundStyle(isSelected ? Color.atlOnTeal : Color.atlTextPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: AtlanLayout.touchTargetMin)
                        .background {
                            RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                                .fill(isSelected ? AtlanPalette.tealDark : Color.clear)
                        }
                        .overlay {
                            if !isSelected {
                                RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                                    .strokeBorder(Color.atlHairlineStrong, lineWidth: 1)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .atlAnimation(AtlanMotion.precision, value: isSelected)
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(.horizontal, AtlanSpace.sm)
        .padding(.vertical, AtlanSpace.xs)
    }

    // MARK: Building blocks

    private func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(title).atlEyebrow()
            VStack(alignment: .leading, spacing: 1) {
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, AtlanSpace.xs)
            .atlGlass(.subtle)
        }
    }

    private func toggle(_ title: String, detail: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                Text(detail)
                    .font(AtlanFont.caption)
                    .foregroundStyle(Color.atlTextMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(AtlanPalette.tealDark)
        .padding(.horizontal, AtlanSpace.sm)
        .padding(.vertical, AtlanSpace.xs)
        .frame(minHeight: AtlanLayout.touchTargetMin)
    }

    /// A labelled value with − and + either side. Not SwiftUI's `Stepper`:
    /// that renders a single fused control well under the 48pt floor per half,
    /// which is the one dimension this design system will not negotiate on.
    private func stepper(
        _ title: String,
        value: Binding<Int>,
        step: Int,
        range: ClosedRange<Int>,
        format: @escaping (Int) -> String
    ) -> some View {
        HStack(spacing: AtlanSpace.xs) {
            Text(title)
                .font(AtlanFont.body)
                .foregroundStyle(Color.atlTextPrimary)
                .lineLimit(1)

            Spacer(minLength: AtlanSpace.xs)

            stepperButton("−", enabled: value.wrappedValue - step >= range.lowerBound) {
                value.wrappedValue = max(value.wrappedValue - step, range.lowerBound)
            }

            Text(format(value.wrappedValue))
                .font(AtlanFont.metric(17))
                .monospacedDigit()
                .foregroundStyle(Color.atlTextPrimary)
                .frame(minWidth: 96)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            stepperButton("+", enabled: value.wrappedValue + step <= range.upperBound) {
                value.wrappedValue = min(value.wrappedValue + step, range.upperBound)
            }
        }
        .padding(.horizontal, AtlanSpace.sm)
        .padding(.vertical, AtlanSpace.xs)
        .frame(minHeight: AtlanLayout.touchTargetMin)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
        .accessibilityValue(format(value.wrappedValue))
    }

    private func stepperButton(_ glyph: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(glyph)
                .font(AtlanFont.h3)
                .foregroundStyle(enabled ? Color.atlAccentSecondary : Color.atlTextMuted)
                .frame(width: AtlanLayout.touchTargetMin, height: AtlanLayout.touchTargetMin)
                .background(Circle().fill(Color.atlTextPrimary.opacity(0.06)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(glyph == "+" ? Copy.increase(language) : Copy.decrease(language))
    }

    /// `m:ss per unit` — the way a pace clock reads, not the way a duration
    /// formatter would render it.
    private func paceLabel(_ seconds: Int, per unit: String) -> String {
        String(format: "%d:%02d /%@", seconds / 60, seconds % 60, unit)
    }

    @ViewBuilder
    private func row<Footnote: View>(
        _ title: String,
        value: String,
        @ViewBuilder footnote: () -> Footnote = { EmptyView() }
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                Spacer(minLength: AtlanSpace.sm)
                Text(value)
                    .font(AtlanFont.metric(15))
                    .foregroundStyle(Color.atlTextSecondary)
            }
            footnote()
        }
        .padding(.horizontal, AtlanSpace.sm)
        .padding(.vertical, AtlanSpace.xs)
        .frame(minHeight: AtlanLayout.touchTargetMin)
        .accessibilityElement(children: .combine)
    }

    private func rowLabel(_ title: String, detail: String, trailing: AtlanIcon) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                Text(detail)
                    .font(AtlanFont.caption)
                    .foregroundStyle(Color.atlTextMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: AtlanSpace.sm)
            trailing.image(size: 14)
                .foregroundStyle(Color.atlAccentSecondary)
        }
        .padding(.horizontal, AtlanSpace.sm)
        .padding(.vertical, AtlanSpace.xs)
        .frame(minHeight: AtlanLayout.touchTargetMin)
        .contentShape(Rectangle())
    }
}

// MARK: - Version

extension Bundle {
    var shortVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }
}

// MARK: - Copy

private enum Copy {
    static let settings = Bilingual("Settings", "Ajustes")
    static let howAtlanBehaves = Bilingual("How Atlan behaves", "Cómo se comporta Atlan")

    static let language = Bilingual("Language", "Idioma")
    static let languageCaption = Bilingual(
        "App text follows this choice. Coach messages and session content stay as written until that's bilingual too.",
        "El texto de la app sigue esta elección. Los mensajes del entrenador y el contenido de las sesiones quedan como están escritos hasta que eso también sea bilingüe."
    )

    static let notifications = Bilingual("Notifications", "Notificaciones")
    static let sessionReminders = Bilingual("Session reminders", "Recordatorios de sesión")
    static let sessionRemindersDetail = Bilingual("The morning of a planned session.", "La mañana de una sesión planificada.")
    static let sessionSwapper = Bilingual("Session Swapper", "Cambiador de sesión")
    static let sessionSwapperDetail = Bilingual(
        "When a session no longer fits the day, and an alternative does.",
        "Cuando una sesión ya no encaja en el día, y una alternativa sí."
    )
    static let coachReplies = Bilingual("Coach replies", "Respuestas del entrenador")
    static let coachRepliesDetail = Bilingual("Async. Never a badge on the dashboard.", "Asíncrono. Nunca un contador en el panel.")

    static let paceZones = Bilingual("Pace zones", "Zonas de ritmo")
    static let useMyPaceZones = Bilingual("Use my pace zones", "Usar mis zonas de ritmo")
    static let useMyPaceZonesDetail = Bilingual(
        "Recalculates every target, countdown and rest from your own threshold instead of the pace on the prescription.",
        "Recalcula cada objetivo, cuenta regresiva y descanso desde tu propio umbral en lugar del ritmo de la prescripción."
    )
    static let swimThreshold = Bilingual("Swim threshold", "Umbral de natación")
    static let runThreshold = Bilingual("Run threshold", "Umbral de carrera")
    static let zonesEstimateNote = Bilingual(
        "Easy, tempo and VO₂max targets are scaled from these. The scaling is an estimate, not a lab test.",
        "Los objetivos suave, tempo y VO₂max se escalan a partir de esto. Es una estimación, no una prueba de laboratorio."
    )

    static let timing = Bilingual("Timing", "Tiempos")
    static let advanceWhenClockRunsOut = Bilingual("Advance when the clock runs out", "Avanzar cuando el reloj llega a cero")
    static let advanceWhenClockRunsOutDetail = Bilingual(
        "Off, an effort waits for you to say the wall was touched. Rests always advance on their own.",
        "Desactivado, un esfuerzo espera a que confirmes que tocaste la pared. Los descansos siempre avanzan solos."
    )
    static let defaultRest = Bilingual("Default rest", "Descanso predeterminado")
    static let defaultRestNote = Bilingual(
        "Used between repeats when the session prescribes neither a rest nor a send-off.",
        "Se usa entre repeticiones cuando la sesión no prescribe ni descanso ni salida."
    )

    static let training = Bilingual("Training", "Entrenamiento")
    static let units = Bilingual("Units", "Unidades")
    static let metric = Bilingual("Metric", "Métrico")
    static let unitsNote = Bilingual(
        "Endurance sport is metric everywhere. Distances are never region-converted.",
        "El deporte de resistencia es métrico en todas partes. Las distancias nunca se convierten por región."
    )
    static let reRunCalibration = Bilingual("Re-run calibration", "Repetir la calibración")
    static let reRunCalibrationDetail = Bilingual(
        "Four questions. Tunes autonomy, depth, and notification cadence.",
        "Cuatro preguntas. Ajusta autonomía, profundidad y frecuencia de avisos."
    )
    static let reRunCalibrationHint = Bilingual("Reopens the four calibration questions", "Vuelve a abrir las cuatro preguntas de calibración")

    static let privacy = Bilingual("Privacy", "Privacidad")
    static let shareAnonymisedData = Bilingual("Share anonymised training data", "Compartir datos de entrenamiento anónimos")
    static let shareAnonymisedDataDetail = Bilingual(
        "Off by default, and off means off. Nothing leaves the device while this is off.",
        "Desactivado por defecto, y desactivado significa desactivado. Nada sale del dispositivo mientras esto esté apagado."
    )

    static let about = Bilingual("About", "Acerca de")
    static let version = Bilingual("Version", "Versión")
    static let offline = Bilingual("Offline", "Sin conexión")
    static let full = Bilingual("Full", "Completo")
    static let offlineNote = Bilingual(
        "Sessions, targets and history are cached. The app works with the phone in airplane mode.",
        "Las sesiones, objetivos e historial quedan en caché. La app funciona con el teléfono en modo avión."
    )

    static let increase = Bilingual("Increase", "Aumentar")
    static let decrease = Bilingual("Decrease", "Disminuir")
}
