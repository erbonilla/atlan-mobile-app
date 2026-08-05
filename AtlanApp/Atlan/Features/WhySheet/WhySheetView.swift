//
//  WhySheetView.swift
//  Atlan
//
//  Voice ratio: Sage 95 / Hero 5 — the strongest Sage surface in the product.
//  Zero motivational copy. No "great question!" warmth.
//  Mechanism first, prescription second, attribution third.
//
//  A bottom sheet, not a modal takeover: the session view stays partly visible
//  behind it. The user is still in their workout context, not interrupted by it.
//

import SwiftUI
import AtlanDesign
import AtlanContent
import AtlanCore

struct WhySheetView: View {
    let rationaleKey: String
    let language: AtlanLanguage
    @Environment(\.dismiss) private var dismiss

    private var entry: WhyEntry? { WhyCatalog.entry(for: rationaleKey) }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let entry {
                    content(entry)
                } else {
                    missingContent
                }
            }
            .background(Color.atlBackground.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        AtlanIcon.close.image(size: 16, weight: .bold)
                            .foregroundStyle(Color.atlTextSecondary)
                    }
                    .atlTouchTarget()
                    .accessibilityLabel(Copy.close(language))
                }
            }
        }
        // Underlying context stays visible — that is the architectural point.
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.atlBackground)
    }

    // Entry content — eyebrow, title, mechanism, bullets, prescription,
    // citation — is authored source material from AtlanContent, the same
    // category as a coach's session copy. It stays in the language it was
    // authored in until that catalog is itself bilingual; only the chrome
    // around it follows the athlete's language choice.
    private func content(_ entry: WhyEntry) -> some View {
        VStack(alignment: .leading, spacing: AtlanSpace.md) {
            Text(entry.eyebrow).atlEyebrow()
            Text(entry.title).atlHeading(AtlanFont.h2)

            Text(entry.mechanism).atlBody()

            VStack(alignment: .leading, spacing: AtlanSpace.xs) {
                Text(Copy.mechanism(language)).atlEyebrow()
                ForEach(entry.bullets, id: \.self) { bullet in
                    HStack(alignment: .top, spacing: AtlanSpace.xs) {
                        Circle()
                            .fill(Color.atlAccentSecondary)
                            .frame(width: 4, height: 4)
                            .padding(.top, 8)
                        Text(bullet).atlBody()
                    }
                }
            }

            Text(entry.prescription).atlBody()

            citation(entry.citation)
        }
        .padding(AtlanSpace.md)
    }

    /// Visible at the same scroll depth as the claim — never footer-buried.
    private func citation(_ citation: Citation) -> some View {
        VStack(alignment: .leading, spacing: AtlanSpace.xs) {
            Text(Copy.reference(language)).atlEyebrow()
            Text(citation.formatted)
                .font(AtlanFont.small)
                .italic()
                .foregroundStyle(Color.atlTextSecondary)
        }
        .padding(AtlanSpace.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AtlanRadius.md, style: .continuous)
                .fill(Color.atlAccentSecondary.opacity(0.10))
        )
    }

    /// A prescription with no source is a content bug, and says so plainly
    /// rather than quietly rendering an empty sheet.
    private var missingContent: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.sm) {
            Text(Copy.depth(language)).atlEyebrow()
            Text(Copy.missingTitle(language)).atlHeading(AtlanFont.h3)
            Text(Copy.missingBody(language)).atlSecondary()
            Text(rationaleKey)
                .font(AtlanFont.metric(12))
                .foregroundStyle(Color.atlTextMuted)
        }
        .padding(AtlanSpace.md)
    }
}

private enum Copy {
    static let close = Bilingual("Close", "Cerrar")
    static let mechanism = Bilingual("Mechanism", "Mecanismo")
    static let reference = Bilingual("Reference", "Referencia")
    static let depth = Bilingual("Depth", "Detalle")
    static let missingTitle = Bilingual("Explanation not yet written", "Explicación aún no escrita")
    static let missingBody = Bilingual(
        "This prescription has no sourced explanation yet. Every \u{201C}why\u{201D} carries a source, or the \u{201C}why\u{201D} doesn\u{2019}t ship.",
        "Esta prescripción todavía no tiene una explicación con fuente. Todo \u{201C}porqué\u{201D} lleva una fuente, o el \u{201C}porqué\u{201D} no sale."
    )
}
