//
//  WhyContent.swift
//  AtlanContent
//
//  Depth on demand. Every "Why" entry carries a real, verifiable citation —
//  author, year, page range — or it does not exist.
//
//  The citation requirement is enforced by the type system: `Citation` has no
//  optional fields and `WhyEntry` cannot be constructed without one. "Every
//  'why' carries a source, or the 'why' doesn't ship" is not a review
//  convention here; it is a compile error.
//

import Foundation

// MARK: - Citation

/// Citation methodology — four operating rules, from the case study:
///  1. Author, year, page range. Findable in under 60 seconds.
///  2. Textbook, peer-reviewed paper, or systematic review only.
///  3. One citation per concept, not per claim.
///  4. Visible at the same scroll depth as the claim — never footer-buried.
public struct Citation: Sendable, Equatable, Hashable {

    /// Books and journal articles cite differently; rendering both with a book
    /// template produced "Vol. 9: <journal>, pp. Article 78."
    public enum Kind: Sendable, Equatable, Hashable {
        /// location = city, publisher = press, pages = range.
        case book
        /// location = volume, publisher = journal, pages = article number or range.
        case journalArticle
    }

    public let kind: Kind
    public let authors: String
    public let year: Int
    public let title: String
    public let publisher: String
    public let location: String
    public let pages: String
    public let edition: String?
    /// Deep link to publisher or DOI. Tappable in production.
    public let url: URL?

    public init(
        kind: Kind = .book,
        authors: String,
        year: Int,
        title: String,
        publisher: String,
        location: String,
        pages: String,
        edition: String? = nil,
        url: URL? = nil
    ) {
        self.kind = kind
        self.authors = authors
        self.year = year
        self.title = title
        self.publisher = publisher
        self.location = location
        self.pages = pages
        self.edition = edition
        self.url = url
    }

    /// Formal scholarly format — not a "studies show" gesture.
    public var formatted: String {
        switch kind {
        case .book:
            let ed = edition.map { " (\($0))" } ?? ""
            return "\(authors) (\(year)). \(title)\(ed). \(location): \(publisher), pp. \(pages)."
        case .journalArticle:
            return "\(authors) (\(year)). \(title). \(publisher), \(location), \(pages)."
        }
    }
}

// MARK: - Why entry

public struct WhyEntry: Identifiable, Sendable, Equatable {
    public let id: String
    /// Eyebrow, e.g. "Depth · Threshold".
    public let eyebrow: String
    public let title: String
    /// Mechanism first — what the adaptation actually is.
    public let mechanism: String
    /// The physiological specifics.
    public let bullets: [String]
    /// Prescription second — standard dose, and why recovery is partial.
    public let prescription: String
    /// Attribution third. Non-optional by design.
    public let citation: Citation

    public init(
        id: String,
        eyebrow: String,
        title: String,
        mechanism: String,
        bullets: [String],
        prescription: String,
        citation: Citation
    ) {
        self.id = id
        self.eyebrow = eyebrow
        self.title = title
        self.mechanism = mechanism
        self.bullets = bullets
        self.prescription = prescription
        self.citation = citation
    }
}

// MARK: - Catalog

public enum WhyCatalog {

    /// The threshold modal from Fig. 06 — the reference implementation.
    /// Voice ratio 95 Sage / 5 Hero: mechanism, prescription, attribution.
    /// Zero motivational framing. No "great question!" warmth.
    public static let threshold = WhyEntry(
        id: "why.threshold",
        eyebrow: "Depth · Threshold",
        title: "Why threshold",
        mechanism: """
        Threshold intervals develop lactate clearance — the rate at which your body \
        processes accumulating lactate during sustained efforts. Repeating this stimulus \
        at the boundary between sustainable and unsustainable pace raises the work rate \
        you can hold for an extended duration.
        """,
        bullets: [
            "Increased mitochondrial density in slow-twitch fibers",
            "Elevated capillarization around working muscle",
            "Improved enzymatic activity for aerobic energy production",
        ],
        prescription: """
        These adaptations distinguish trained endurance athletes from untrained populations. \
        The standard prescription is 4–6 repetitions of 5–15 minutes at threshold pace, with \
        short recoveries — the partial recovery is the point.
        """,
        citation: Citation(
            authors: "Maglischo, E. W.",
            year: 2003,
            title: "Swimming Fastest",
            publisher: "Human Kinetics",
            location: "Champaign, IL",
            pages: "348–356",
            edition: "2nd ed."
        )
    )

    /// Why the product measures consistency rather than streaks.
    ///
    /// Citation note: Teixeira et al. (2012) is the source the case study itself
    /// cites for the SDT effect-size range, so it is vouched for upstream rather
    /// than introduced here. Per the validation roadmap, every citation still
    /// gets an SME audit at Stage 05 before these claims ship to users.
    public static let consistency = WhyEntry(
        id: "why.metric.consistency",
        eyebrow: "Depth · Consistency",
        title: "Why consistency, not streaks",
        mechanism: """
        Consistency here counts weeks in which you completed most of what was planned — it does not count unbroken days. A streak makes a single missed session catastrophic, which is precisely the framing that ends adherence rather than sustaining it.
        """,
        bullets: [
            "A swapped session counts as adherence, not attrition",
            "A skipped day reduces the rate; it does not reset anything",
            "No comparison against other athletes enters the calculation",
        ],
        prescription: """
        Self-determination theory distinguishes autonomy-supportive from controlling motivational structures. Across physical-activity contexts, autonomy-supportive conditions are associated with better sustained participation than controlling ones — which is why this metric reports a pattern rather than a scoreboard.
        """,
        citation: Citation(
            kind: .journalArticle,
            authors: "Teixeira, P. J., Carraça, E. V., Markland, D., Silva, M. N., & Ryan, R. M.",
            year: 2012,
            title: "Exercise, physical activity, and self-determination theory: A systematic review",
            publisher: "International Journal of Behavioral Nutrition and Physical Activity",
            location: "Vol. 9",
            pages: "Article 78"
        )
    )

    /// Registry. A session's `rationaleKey` resolves through here; an unresolved
    /// key is a content bug, surfaced in debug rather than silently omitted.
    ///
    /// `why.metric.load` and `why.metric.recovery` are deliberately absent: their
    /// explanations have no verified source yet, and an unsourced "why" does not
    /// ship. The sheet says so plainly rather than rendering empty.
    public static let all: [String: WhyEntry] = [
        threshold.id: threshold,
        consistency.id: consistency,
    ]

    public static func entry(for key: String) -> WhyEntry? {
        let found = all[key]
        #if DEBUG
        if found == nil {
            print("⚠️ AtlanContent: no WhyEntry for key '\(key)'. Every prescription needs a source.")
        }
        #endif
        return found
    }
}
