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

@Suite("History counts what was done, not what was planned")
struct RecordedTraining {
    /// Runs the first `efforts` of 4 × 250 m, then stops.
    private func stopped(after efforts: Int, of session: Session) -> SessionRunSummary {
        var run = SessionRun(session: session)
        run.start(at: monday)
        for _ in 0..<efforts {
            run.complete(at: monday)
            if run.isResting { run.skip(at: monday) }
        }
        let end = monday.addingTimeInterval(300)
        run.finish(at: end)
        return run.summary(at: end)
    }

    private func swim() -> Session {
        var swim = session()
        swim.blocks[0].distance = Measurement(value: 1000, unit: .meters)
        return swim
    }

    @Test("Stopping early counts only the distance and time completed")
    func partial() throws {
        let swim = swim()
        var log = TrainingLog(currentWeek: week([swim]))
        log.record(stopped(after: 2, of: swim), forSession: swim.id)

        let recorded = try #require(log.currentWeek.sessions.first)
        #expect(recorded.state == .completed)
        #expect(recorded.completedDistance == Measurement(value: 500, unit: .meters))
        #expect(recorded.completedDuration == .seconds(300))
        #expect(recorded.distance == swim.distance)
    }

    @Test("Stopping before the first effort ends counts nothing")
    func nothingDone() throws {
        let swim = swim()
        var log = TrainingLog(currentWeek: week([swim]))
        log.record(stopped(after: 0, of: swim), forSession: swim.id)
        let recorded = try #require(log.currentWeek.sessions.first)
        #expect(recorded.state == .skipped)
        #expect(recorded.completedDistance == nil)
        #expect(recorded.completedDuration == .zero)
    }

    @Test("Timed work claims its distance only when it was finished")
    func timedWork() {
        var timed = session(discipline: .run)
        timed.blocks = [SessionBlock(kind: .mainSet, detail: "2 × 10 min", duration: .seconds(1200), repeats: 2)]
        var log = TrainingLog(currentWeek: week([timed]))
        log.record(stopped(after: 1, of: timed), forSession: timed.id)
        #expect(log.currentWeek.sessions[0].completedDistance == nil)
        log.record(stopped(after: 2, of: timed), forSession: timed.id)
        #expect(log.currentWeek.sessions[0].completedDistance == timed.distance)
    }

    @Test("Past weeks show recorded sessions only, newest first")
    func pastWeeks() {
        let swim = swim()
        // An example session that came already marked as completed.
        var log = TrainingLog(currentWeek: week([session(state: .completed), swim]))
        log.record(stopped(after: 4, of: swim), forSession: swim.id)

        let club = Session.clubClass(ClassSlot(.monday, 17), at: day(7))
        log.startNewWeekIfNeeded(on: day(7), calendar: calendar) { week([club], startingOn: day(7)) }
        log.setState(.completed, forSession: club.id)
        log.startNewWeekIfNeeded(on: day(14), calendar: calendar) { week([session(on: day(14))], startingOn: day(14)) }
        log.startNewWeekIfNeeded(on: day(21), calendar: calendar) { week([], startingOn: day(21)) }

        #expect(log.recordedPastWeeks.map { $0.sessions.map(\.id) } == [[club.id], [swim.id]])
        #expect(log.pastWeeks.count == 3)
    }

    @Test("The example week's own results are not the athlete's")
    func exampleSessions() {
        let swim = swim()
        var log = TrainingLog(currentWeek: week([
            session(state: .completed), session(state: .skipped), session(discipline: .rest), swim,
        ]))
        #expect(!log.currentWeek.sessions.contains(where: \.isRecorded))
        log.record(stopped(after: 0, of: swim), forSession: swim.id)
        #expect(log.currentWeek.sessions.filter(\.isRecorded).map(\.id) == [swim.id])
    }

    @Test("What was done survives a restart")
    func persistence() throws {
        let swim = swim()
        var log = TrainingLog(currentWeek: week([swim]))
        log.record(stopped(after: 2, of: swim), forSession: swim.id)
        #expect(try JSONDecoder().decode(TrainingLog.self, from: JSONEncoder().encode(log)) == log)
    }
}
