//
//  ClassPickerView.swift
//  Atlan
//
//  The athlete's plan, then the classes they intend to go to. Opened from Plan.
//
//  This is not a booking, and nothing on it may read like one: no places left,
//  no reserve, no hurry. Any plan can use any class, and the coach places people
//  by level, so no class is ever marked as unsuitable.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct ClassPickerView: View {
    let language: AtlanLanguage
    var onSave: (ClubChoice) -> Void

    @State private var plan: ClubPlan?
    @State private var slots: Set<ClassSlot>
    @Environment(\.dismiss) private var dismiss

    init(language: AtlanLanguage, current: ClubChoice?, onSave: @escaping (ClubChoice) -> Void) {
        self.language = language
        self.onSave = onSave
        _plan = State(initialValue: current?.plan)
        _slots = State(initialValue: Set(current?.slots ?? []))
    }

    private var choice: ClubChoice? {
        plan.flatMap { ClubChoice(plan: $0, slots: slots) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                    Text(Copy.title(language))
                        .atlHeading(AtlanFont.h2)
                        .fixedSize(horizontal: false, vertical: true)
                    plans
                    if let plan { classes(for: plan) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(AtlanSpace.md)
            }
            .background(Color.atlBackground.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) { footer }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Copy.close(language)) { dismiss() }
                }
            }
        }
        .tint(Color.atlAccentText)
        .presentationBackground(Color.atlBackground)
    }

    private var plans: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(Copy.yourPlan(language)).atlEyebrow()
            ForEach(ClubPlan.allCases) { candidate in
                option(
                    candidate.name,
                    detail: candidate.frequency(language),
                    isOn: candidate == plan
                ) {
                    // Classes picked for a bigger plan may not fit a smaller one.
                    if slots.count > candidate.classesPerWeek { slots = [] }
                    plan = candidate
                }
            }
        }
    }

    private func classes(for plan: ClubPlan) -> some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                Text(Copy.pick(language, plan.classesPerWeek)).atlEyebrow()
                Text(Copy.byLevel(language))
                    .atlSecondary()
                    .fixedSize(horizontal: false, vertical: true)
            }

            ForEach(ClubWeekday.allCases, id: \.self) { day in
                VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                    Text(day.displayName(language))
                        .font(AtlanFont.body)
                        .foregroundStyle(Color.atlTextPrimary)
                    if day == .tuesday {
                        Text(Copy.tuesdayNote(language))
                            .font(AtlanFont.caption)
                            .foregroundStyle(Color.atlTextMuted)
                    }
                    ForEach(ClubTimetable.slots.filter { $0.weekday == day }) { slot in
                        option(slot.timeLabel, detail: nil, isOn: slots.contains(slot)) {
                            toggle(slot, limit: plan.classesPerWeek)
                        }
                        .disabled(!slots.contains(slot) && slots.count >= plan.classesPerWeek && plan.classesPerWeek > 1)
                        .accessibilityLabel("\(day.displayName(language)), \(slot.timeLabel)")
                    }
                }
            }
        }
    }

    private func toggle(_ slot: ClassSlot, limit: Int) {
        if slots.contains(slot) {
            slots.remove(slot)
        } else if limit == 1 {
            slots = [slot]
        } else if slots.count < limit {
            slots.insert(slot)
        }
    }

    private func option(
        _ title: String, detail: String?, isOn: Bool, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: AtlanSpace.sm) {
                Circle()
                    .strokeBorder(isOn ? Color.atlAccentSecondary : Color.atlTextMuted,
                                  lineWidth: isOn ? 6 : 1)
                    .frame(width: 18, height: 18)
                Text(title)
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                Spacer(minLength: AtlanSpace.xs)
                if let detail {
                    Text(detail)
                        .font(AtlanFont.caption)
                        .foregroundStyle(Color.atlTextMuted)
                }
            }
            .padding(.horizontal, AtlanSpace.sm)
            .padding(.vertical, AtlanSpace.xs)
            .frame(minHeight: AtlanLayout.touchTargetMin)
            .background {
                RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                    .fill(isOn ? Color.atlAccentSecondary.opacity(0.10) : Color.atlSurface.opacity(0.5))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var footer: some View {
        AtlanButton(Copy.save(language), style: .primary) {
            guard let choice else { return }
            onSave(choice)
            dismiss()
        }
        .disabled(choice == nil)
        .padding(AtlanSpace.md)
        .background {
            Color.atlBackground
                .ignoresSafeArea()
                .overlay(alignment: .top) { Rectangle().fill(Color.atlHairline).frame(height: 1) }
        }
    }
}

private enum Copy {
    static let title = Bilingual("Your plan and class times", "Tu plan y tus horarios")
    static let yourPlan = Bilingual("Your plan", "Tu plan")
    static let byLevel = Bilingual(
        "Any slot, by level. The coach places you.",
        "Cualquier horario, según tu nivel. El coach te ubica."
    )
    static let tuesdayNote = Bilingual("From January 2027", "Desde enero de 2027")
    static let save = Bilingual("Save my classes", "Guardar mis clases")
    static let close = Bilingual("Close", "Cerrar")

    static func pick(_ language: AtlanLanguage, _ count: Int) -> String {
        switch language {
        case .english: count == 1 ? "Pick 1 class a week" : "Pick \(count) classes a week"
        case .spanish: count == 1 ? "Elige 1 clase por semana" : "Elige \(count) clases por semana"
        }
    }
}
