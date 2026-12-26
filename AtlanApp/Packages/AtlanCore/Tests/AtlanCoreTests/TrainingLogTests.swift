//
//  TrainingLogTests.swift
//  AtlanCoreTests
//

import Testing
import Foundation
@testable import AtlanCore

private let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "America/Costa_Rica")!
    return calendar
}()

/// Noon on a fixed Monday, so no test depends on the day it runs.
private let monday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 2, hour: 12))!

private func day(_ offset: Int) -> Date {
    calendar.date(byAdding: .day, value: offset, to: monday)!
}

private func session(
    on date: Date = monday, state: Session.State = .planned, discipline: Discipline = .pool
) -> Session {
    Session(
        date: date, discipline: discipline, title: "Threshold",
        distance: Measurement(value: 1000, unit: .meters),
        estimatedDuration: .seconds(1800), intensity: .threshold,
        blocks: [SessionBlock(kind: .mainSet, detail: "4 × 100m", repeats: 4, restBetweenReps: .seconds(20))],
        targetPace: Pace(seconds: 95, per: Measurement(value: 100, unit: .meters)),
        sendOff: .seconds(120), state: state
    )
}

private func week(_ sessions: [Session], startingOn start: Date = monday) -> TrainingWeek {
    TrainingWeek(startDate: start, sessions: sessions, blockIndex: 1, blockTotal: 12)
}

@Suite("Training survives a restart")
struct TrainingLogPersistence {
    private let file = TrainingLogFile(
        url: FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("training-log.json")
    )

    @Test("Nothing saved yet is not an error")
    func firstLaunch() throws {
        #expect(try file.load() == nil)
    }

    @Test("A finished session is still finished after reloading")
    func roundTrip() throws {
        let swim = session()
        var log = TrainingLog(currentWeek: week([swim]))
        log.setState(.completed, forSession: swim.id)
        try file.save(log)

        let reloaded = try file.load()
        #expect(reloaded == log)
        #expect(reloaded?.currentWeek.sessions.first?.state == .completed)
    }

    @Test("A damaged file throws, and is set aside with its contents intact")
    func damagedFile() throws {
        try file.save(TrainingLog(currentWeek: week([])))
        let damaged = Data("not json".utf8)
        try damaged.write(to: file.url)

        #expect(throws: (any Error).self) { try file.load() }
        let moved = try file.setAside()
        #expect(try Data(contentsOf: moved) == damaged)
        #expect(try file.load() == nil)
    }

    @Test("A file from a newer app version is refused, not misread")
    func newerVersion() throws {
        try file.save(TrainingLog(currentWeek: week([])))
        let text = try String(contentsOf: file.url, encoding: .utf8)
        try text.replacingOccurrences(of: "\"version\":1", with: "\"version\":99")
            .write(to: file.url, atomically: true, encoding: .utf8)

        #expect(throws: TrainingLogFile.LoadError.unsupportedVersion(99)) { try file.load() }
    }
}

@Suite("A new week never erases the last one")
struct TrainingLogWeeks {

    @Test("The week covers seven days and no more")
    func coverage() {
        let current = week([])
        #expect(!current.covers(day(-1), calendar: calendar))
        #expect(current.covers(calendar.startOfDay(for: monday), calendar: calendar))
        #expect(current.covers(day(6), calendar: calendar))
        #expect(!current.covers(day(7), calendar: calendar))
    }

    @Test("Nothing changes during the week")
    func sameWeek() {
        var log = TrainingLog(currentWeek: week([session()]))
        let before = log
        #expect(!log.startNewWeekIfNeeded(on: day(6), calendar: calendar) { week([]) })
        #expect(log == before)
    }

    @Test("An ended week is kept")
    func nextWeek() {
        let finished = week([session(state: .completed)])
        let next = week([session(on: day(7))], startingOn: day(7))
        var log = TrainingLog(currentWeek: finished)
        #expect(log.startNewWeekIfNeeded(on: day(7), calendar: calendar) { next })
        #expect(log.pastWeeks == [finished])
        #expect(log.currentWeek == next)
    }
}

@Suite("Home shows the session that still matters")
struct SessionForDay {

    @Test("A session that can be started comes before one that has ended")
    func startableFirst() {
        let done = session(state: .completed)
        let open = session()
        #expect(week([done, open]).session(on: monday, calendar: calendar) == open)
        #expect(week([done]).session(on: monday, calendar: calendar) == done)
        #expect(week([done]).session(on: day(1), calendar: calendar) == nil)
    }

    @Test("Rest and ended sessions cannot be started")
    func startable() {
        #expect(session().isStartable)
        #expect(session(state: .inProgress).isStartable)
        #expect(!session(state: .completed).isStartable)
        #expect(!session(state: .skipped).isStartable)
        #expect(!session(state: .swapped).isStartable)
        #expect(!session(discipline: .rest).isStartable)
    }
}
