//
//  Club.swift
//  AtlanCore
//
//  The club as it really runs: its three swim plans, its weekly timetable, and
//  the week those give an athlete. The facts come from the club's PRODUCT
//  document (4.13.0, 25 December 2026).
//
//  Nothing here invents a workout. A class says when and where; what happens in
//  the water is the coach's to decide on the day.
//

import Foundation

// MARK: - Plans

/// The names stay in Spanish in both languages.
public enum ClubPlan: String, Codable, Sendable, CaseIterable, Identifiable {
    case delfin, tiburon, orca

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .delfin:  "Delfín"
        case .tiburon: "Tiburón"
        case .orca:    "Orca"
        }
    }

    public var classesPerWeek: Int {
        switch self {
        case .delfin:  1
        case .tiburon: 2
        case .orca:    3
        }
    }
}

// MARK: - Timetable

/// Raw values match `Calendar`'s weekday numbers.
public enum ClubWeekday: Int, Codable, Sendable, CaseIterable {
    case monday = 2, tuesday, wednesday, thursday, friday, saturday
}

public struct ClassSlot: Codable, Sendable, Hashable, Identifiable {
    public let weekday: ClubWeekday
    public let hour: Int
    public let minute: Int

    public init(_ weekday: ClubWeekday, _ hour: Int, _ minute: Int = 0) {
        self.weekday = weekday
        self.hour = hour
        self.minute = minute
    }

    public var id: String { "\(weekday.rawValue)-\(hour)-\(minute)" }

    /// "5:00 p.m.", which the club writes the same way in both languages.
    public var timeLabel: String {
        String(format: "%d:%02d %@", (hour + 11) % 12 + 1, minute, hour < 12 ? "a.m." : "p.m.")
    }
}

public enum ClubTimetable {
    /// Any plan can use any class. The coach places people by level.
    public static let slots: [ClassSlot] = [
        ClassSlot(.monday, 16), ClassSlot(.monday, 17), ClassSlot(.monday, 18),
        ClassSlot(.tuesday, 19),
        ClassSlot(.wednesday, 16), ClassSlot(.wednesday, 17), ClassSlot(.wednesday, 18),
        ClassSlot(.thursday, 19),
        ClassSlot(.friday, 16), ClassSlot(.friday, 17),
        ClassSlot(.saturday, 8, 30), ClassSlot(.saturday, 9, 30),
    ]

    public static let classDuration: Duration = .seconds(60 * 60)

    /// The club is in Costa Rica, whatever the phone's time zone says.
    public static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Costa_Rica") ?? .current
        return calendar
    }()

    /// Tuesday starts in January 2027. The club has given no exact first date.
    public static func firstDay(of slot: ClassSlot) -> Date? {
        guard slot.weekday == .tuesday else { return nil }
        return calendar.date(from: DateComponents(year: 2027, month: 1, day: 1))
    }
}

// MARK: - Choice

/// The plan an athlete is on and the classes they intend to go to. It is a note
/// to themselves, not a booking.
public struct ClubChoice: Codable, Sendable, Equatable {
    public let plan: ClubPlan
    /// In timetable order, and never more than the plan includes.
    public let slots: [ClassSlot]

    /// Nil unless there is exactly one real class for each weekly session.
    public init?(plan: ClubPlan, slots: Set<ClassSlot>) {
        let ordered = ClubTimetable.slots.filter(slots.contains)
        guard ordered.count == slots.count, ordered.count == plan.classesPerWeek else { return nil }
        self.plan = plan
        self.slots = ordered
    }

    /// The seven days from `date`, holding the chosen classes and nothing else.
    /// A class that has already ended today is left out.
    public func week(from date: Date) -> TrainingWeek {
        let calendar = ClubTimetable.calendar
        let start = calendar.startOfDay(for: date)
        var sessions: [Session] = []

        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { continue }
            for slot in slots where slot.weekday.rawValue == calendar.component(.weekday, from: day) {
                guard let begins = calendar.date(
                    bySettingHour: slot.hour, minute: slot.minute, second: 0, of: day
                ) else { continue }
                if let first = ClubTimetable.firstDay(of: slot), begins < first { continue }
                guard begins.addingTimeInterval(ClubTimetable.classDuration.atlanSeconds) > date else { continue }
                sessions.append(.clubClass(slot, at: begins))
            }
        }

        // No training block: the club has not set one, so none is claimed.
        return TrainingWeek(startDate: start, sessions: sessions, blockIndex: 0, blockTotal: 0)
    }
}

public extension Session {
    static func clubClass(_ slot: ClassSlot, at date: Date) -> Session {
        Session(
            date: date, discipline: .pool, title: "Swim class",
            estimatedDuration: ClubTimetable.classDuration, intensity: .technique,
            clubClass: slot
        )
    }
}

public extension TrainingWeek {
    /// Whether the week belongs to a numbered block, such as week 18 of 24.
    var hasBlock: Bool { blockTotal > 0 }

    /// The next session on a later day that can still be started.
    func nextSession(after date: Date, calendar: Calendar = .current) -> Session? {
        sessions
            .filter { $0.isStartable && $0.date > date && !calendar.isDate($0.date, inSameDayAs: date) }
            .min { $0.date < $1.date }
    }
}

// MARK: - Contact

public enum ClubContact {
    public static let phoneLabel = "8373-1111"
    public static let directions = URL(string: "https://maps.app.goo.gl/tfSCj2ifG9LqATgbA")!

    /// Opens a WhatsApp chat with the club. The tag shows the message came from
    /// the app, as "(WEB)" does for the website.
    public static func whatsApp(message: String) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "wa.me"
        components.path = "/50683731111"
        components.queryItems = [URLQueryItem(name: "text", value: "\(message) (APP)")]
        return components.url ?? URL(string: "https://wa.me/50683731111")!
    }
}
