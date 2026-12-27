//
//  ClassDetails.swift
//  Atlan
//
//  What an athlete needs on the way to a club class: when, where, what to bring,
//  and how to reach the coach. It replaces the workout blocks in Session Detail,
//  because the coach sets the workout at the pool.
//

import SwiftUI
import AtlanDesign
import AtlanCore

struct ClassDetails: View {
    let session: Session
    let slot: ClassSlot
    let language: AtlanLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: AtlanSpace.md) {
            VStack(spacing: 1) {
                row(Copy.time(language), slot.timeLabel, Copy.arrive(language))
                row(Copy.pool(language), Copy.poolName(language), Copy.address)
                row(Copy.bring(language), Copy.kit(language), nil)
            }
            .clipShape(RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AtlanRadius.lg, style: .continuous)
                    .strokeBorder(Color.atlHairline, lineWidth: 1)
            }

            LinkButton(title: Copy.directions(language), style: .outline, url: ClubContact.directions)
            LinkButton(
                title: Copy.message(language), style: .ghost,
                url: ClubContact.whatsApp(message: Copy.question(language, slot, session.date))
            )
        }
    }

    private func row(_ label: String, _ value: String, _ note: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).atlEyebrow()
            Text(value)
                .font(AtlanFont.body)
                .foregroundStyle(Color.atlTextPrimary)
            if let note {
                Text(note)
                    .font(AtlanFont.small)
                    .foregroundStyle(Color.atlTextSecondary)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(AtlanSpace.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.atlSurface.opacity(0.5))
        .accessibilityElement(children: .combine)
    }
}

/// A button that leaves the app, and is announced as a link.
struct LinkButton: View {
    let title: String
    let style: AtlanButton.Style
    let url: URL
    @Environment(\.openURL) private var openURL

    var body: some View {
        AtlanButton(title, style: style, icon: .externalLink) { openURL(url) }
            .accessibilityAddTraits(.isLink)
    }
}

private enum Copy {
    static let time = Bilingual("Time", "Hora")
    static let arrive = Bilingual("Arrive 10 minutes early.", "Llega 10 minutos antes.")
    static let pool = Bilingual("Pool", "Piscina")
    static let poolName = Bilingual("APAMAR pool, Zarcero", "Piscina APAMAR, Zarcero")
    /// Left in Spanish in both languages, as on the website: it is what the
    /// signs and a taxi driver use.
    static let address = "500 m oeste del Parque de Zarcero"
    static let bring = Bilingual("Bring", "Trae")
    static let kit = Bilingual(
        "Swim cap, swimsuit and goggles",
        "Gorra de natación, traje de baño y gafas"
    )
    static let directions = Bilingual("Directions", "Cómo llegar")
    static let message = Bilingual("Message us on WhatsApp", "Escríbenos por WhatsApp")

    static func question(_ language: AtlanLanguage, _ slot: ClassSlot, _ date: Date) -> String {
        let day = date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(language.locale))
        return switch language {
        case .english: "Hi Atlan, I have a question about my class on \(day), \(slot.timeLabel)"
        case .spanish: "Hola Atlan, tengo una consulta sobre mi clase del \(day), \(slot.timeLabel)"
        }
    }
}
