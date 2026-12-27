//
//  TrainingLog.swift
//  AtlanCore
//
//  What the athlete has done, kept on the device.
//
//  One JSON file rather than a database: the whole record is a handful of
//  `Codable` weeks, and it has to be readable offline, before anything else has
//  loaded. If iCloud sync arrives, this is the format to migrate from — hence
//  the version number.
//

import Foundation

// MARK: - Log

public struct TrainingLog: Codable, Sendable, Equatable {
    public static let currentVersion = 1

    public private(set) var version: Int
    public var currentWeek: TrainingWeek
    /// Weeks that have ended, oldest first. Kept so that starting a new week
    /// never erases what the athlete did in the last one.
    public private(set) var pastWeeks: [TrainingWeek]
    /// Nil until the athlete chooses their plan and class times.
    public private(set) var clubChoice: ClubChoice?

    public init(currentWeek: TrainingWeek, pastWeeks: [TrainingWeek] = []) {
        self.version = Self.currentVersion
        self.currentWeek = currentWeek
        self.pastWeeks = pastWeeks
    }

    /// Records how a session ended. Unknown sessions are ignored.
    public mutating func setState(_ state: Session.State, forSession id: Session.ID) {
        guard let index = currentWeek.sessions.firstIndex(where: { $0.id == id }) else { return }
        currentWeek.sessions[index].state = state
    }

    /// Records a finished run: how it ended, and how much of it was done.
    public mutating func record(_ summary: SessionRunSummary, forSession id: Session.ID) {
        guard let index = currentWeek.sessions.firstIndex(where: { $0.id == id }) else { return }
        let distance: Measurement<UnitLength>? = if let planned = summary.plannedDistance {
            summary.distanceCovered ?? Measurement(value: 0, unit: planned.unit)
        } else {
            // Timed work has no distance per effort, so a run that stopped
            // early cannot say how far it went.
            summary.isComplete ? currentWeek.sessions[index].distance : nil
        }
        currentWeek.sessions[index].state = summary.resultingState
        currentWeek.sessions[index].outcome = SessionOutcome(distance: distance, elapsed: summary.elapsed)
    }

    /// Ended weeks for History, newest first, holding only what the athlete
    /// recorded. The example week's made-up sessions are never passed off as
    /// theirs, and a week with nothing recorded is left out.
    public var recordedPastWeeks: [TrainingWeek] {
        pastWeeks.reversed().compactMap { week in
            var recorded = week
            recorded.sessions = week.sessions
                .filter(\.isRecorded)
                .sorted { $0.date > $1.date }
            return recorded.sessions.isEmpty ? nil : recorded
        }
    }

    /// Starts a week of the chosen classes from `date`. Changing the choice
    /// later keeps every class that already has an outcome.
    public mutating func choose(_ choice: ClubChoice, on date: Date) {
        var week = choice.week(from: date)
        if clubChoice == nil {
            pastWeeks.append(currentWeek)
        } else {
            let recorded = currentWeek.sessions.filter { $0.state != .planned }
            week.sessions.removeAll { new in recorded.contains { $0.date == new.date } }
            week.sessions = (recorded + week.sessions).sorted { $0.date < $1.date }
        }
        clubChoice = choice
        currentWeek = week
    }

    /// Moves the current week into the past once it no longer covers `date`.
    /// Returns whether anything changed.
    @discardableResult
    public mutating func startNewWeekIfNeeded(
        on date: Date,
        calendar: Calendar = .current,
        makeWeek: () -> TrainingWeek
    ) -> Bool {
        guard !currentWeek.covers(date, calendar: calendar) else { return false }
        pastWeeks.append(currentWeek)
        currentWeek = makeWeek()
        return true
    }
}

public extension TrainingWeek {
    /// Whether `date` falls in the seven days that begin on `startDate`.
    func covers(_ date: Date, calendar: Calendar = .current) -> Bool {
        let start = calendar.startOfDay(for: startDate)
        guard let end = calendar.date(byAdding: .day, value: 7, to: start) else { return false }
        return date >= start && date < end
    }

    /// The session to show for a day. One that can still be started wins over
    /// one that is already behind the athlete.
    func session(on date: Date, calendar: Calendar = .current) -> Session? {
        let sameDay = sessions.filter { calendar.isDate($0.date, inSameDayAs: date) }
        return sameDay.first(where: \.isStartable) ?? sameDay.first
    }
}

public extension Session {
    /// Whether the athlete gave this session its result. The example week comes
    /// with sessions already marked as completed or skipped; those are not.
    var isRecorded: Bool {
        guard discipline != .rest else { return false }
        return switch state {
        case .planned, .inProgress: false
        case .swapped:              true
        case .completed, .skipped:  outcome != nil || clubClass != nil
        }
    }

    /// Rest is not started, and a session that has ended is not started again.
    var isStartable: Bool {
        guard discipline != .rest else { return false }
        switch state {
        case .planned, .inProgress:           return true
        case .completed, .swapped, .skipped:  return false
        }
    }
}

// MARK: - File

public struct TrainingLogFile: Sendable {

    public enum LoadError: Error, Equatable {
        /// Written by a later version of the app than this one.
        case unsupportedVersion(Int)
    }

    public let url: URL

    public init(url: URL) {
        self.url = url
    }

    /// Nil when nothing has been saved yet. Throws when a file exists but
    /// cannot be read, so the caller never mistakes damage for a first launch.
    public func load() throws -> TrainingLog? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let log = try JSONDecoder().decode(TrainingLog.self, from: Data(contentsOf: url))
        guard log.version <= TrainingLog.currentVersion else {
            throw LoadError.unsupportedVersion(log.version)
        }
        return log
    }

    /// Atomic: an interrupted write leaves the previous file in place.
    public func save(_ log: TrainingLog) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true
        )
        try JSONEncoder().encode(log).write(to: url, options: .atomic)
    }

    /// Renames an unreadable file instead of overwriting it, so the training
    /// data inside can still be recovered.
    @discardableResult
    public func setAside() throws -> URL {
        let destination = url.deletingPathExtension()
            .appendingPathExtension("unreadable-\(UUID().uuidString).json")
        try FileManager.default.moveItem(at: url, to: destination)
        return destination
    }
}
