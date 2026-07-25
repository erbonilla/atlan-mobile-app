//
//  SessionDetailView.swift
//  Atlan
//
//  Screen A from Fig. 06. Voice ratio: Sage 80 / Hero 20.
//
//  Anatomy, in order: header (date · discipline · distance · duration) →
//  warm-up / main set / cool-down blocks with per-block distance → target pace
//  and send-off as a two-column data row → START SESSION.
//
//  The "i" sits INLINE with the term it explains — "threshold" — not floating
//  in a separate column. Outlined, not filled: quiet enough to ignore, visible
//  enough to find. START SESSION is the single Coral element on the screen.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct SessionDetailView: View {
    let session: Session
    var onStart: (Session) -> Void

    @State private var whyKey: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AtlanSpace.lg) {
                header
                blocks
                targets

                AtlanButton("Start session", style: .primary, icon: .caretRight) {
                    onStart(session)
                }
            }
            .padding(.horizontal, AtlanSpace.md)
            .padding(.bottom, AtlanSpace.xxl)
        }
        .background(Color.atlBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $whyKey) { WhySheetView(rationaleKey: $0) }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(session.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                .atlEyebrow()

            HStack(alignment: .firstTextBaseline, spacing: AtlanSpace.xs) {
                if let distance = session.distance {
                    Text(distance.atlanFormatted).atlMetric(40)
                }
                Text("· \(durationLabel)")
                    .font(AtlanFont.small)
                    .foregroundStyle(Color.atlTextSecondary)
            }

            // The affordance sits inline with the term it explains.
            HStack(spacing: 6) {
                Text(session.discipline.displayName)
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextSecondary)
                Text("·").foregroundStyle(Color.atlTextMuted)
                Text(session.intensity.rawValue.capitalized)
                    .font(AtlanFont.body)
                    .foregroundStyle(Color.atlTextPrimary)
                if let key = session.rationaleKey {
                    WhyAffordance { whyKey = key }
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.top, AtlanSpace.sm)
    }

    // MARK: Blocks

    private var blocks: some View {
        VStack(spacing: 1) {
            ForEach(session.blocks) { block in
                HStack(alignment: .top, spacing: AtlanSpace.sm) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(block.kind.displayName).atlEyebrow()
                        Text(block.detail)
                            .font(AtlanFont.body)
                            .foregroundStyle(Color.atlTextPrimary)
                    }
                    Spacer(minLength: AtlanSpace.xs)
                    if let distance = block.distance {
                        Text(distance.atlanFormatted)
                            .font(AtlanFont.metric(13))
                            .monospacedDigit()
                            .foregroundStyle(Color.atlTextMuted)
                    }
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
    }

    // MARK: Targets

    private var targets: some View {
        HStack(spacing: AtlanSpace.sm) {
            if let pace = session.targetPace {
                dataColumn("Target pace", "\(pace.formatted) / \(pace.per.atlanFormatted)")
            }
            if let sendOff = session.sendOff {
                dataColumn("Send-off", format(sendOff))
            }
        }
    }

    private func dataColumn(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(label).atlEyebrow().lineLimit(1).minimumScaleFactor(0.8)
            Text(value).atlMetric(20).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AtlanSpace.sm)
        .atlGlass(.subtle)
    }

    // MARK: Helpers

    private var durationLabel: String {
        "~\(Int(session.estimatedDuration.components.seconds / 60)) min"
    }

    private func format(_ duration: Duration) -> String {
        let total = Int(duration.components.seconds)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

// MARK: - Display names
//
// Kept out of AtlanCore so the model stays free of presentation concerns.
// These become string-catalog lookups when localization lands.

extension Discipline {
    var displayName: String {
        switch self {
        case .pool:      "Pool"
        case .openWater: "Open water"
        case .run:       "Run"
        case .bike:      "Bike"
        case .strength:  "Strength"
        case .rest:      "Rest"
        }
    }
}

extension SessionBlock.Kind {
    var displayName: String {
        switch self {
        case .warmUp:   "Warm-up"
        case .mainSet:  "Main set"
        case .coolDown: "Cool-down"
        case .drill:    "Drill"
        }
    }
}
