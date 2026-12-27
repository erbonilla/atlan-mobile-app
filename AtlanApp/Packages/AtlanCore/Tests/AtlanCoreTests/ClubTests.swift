//
//  ClubTests.swift
//  AtlanCoreTests
//

import Testing
import Foundation
@testable import AtlanCore

private let calendar = ClubTimetable.calendar

private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 9, _ minute: Int = 0) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

/// 11 January 2027 is a Monday.
private let monday = date(2027, 1, 11)

private let mondayAt5 = ClassSlot(.monday, 17)
private let wednesdayAt5 = ClassSlot(.wednesday, 17)
private let tiburon = ClubChoice(plan: .tiburon, slots: [mondayAt5, wednesdayAt5])!

private let sampleWeek = TrainingWeek(
    startDate: monday,
    sessions: [Session(date: monday, discipline: .run, title: "Sample", estimatedDuration: .seconds(60), intensity: .aerobic, state: .completed)],
    blockIndex: 18, blockTotal: 24
)

@Suite("The timetable matches the club's")
struct Timetable {

    @Test("Twelve classes, on the published days and times")
    func classes() {
        let published = ClubTimetable.slots.map { "\($0.weekday) \($0.timeLabel)" }
        #expect(published == [
            "monday 4:00 p.m.", "monday 5:00 p.m.", "monday 6:00 p.m.",
            "tuesday 7:00 p.m.",
            "wednesday 4:00 p.m.", "wednesday 5:00 p.m.", "wednesday 6:00 p.m.",
            "thursday 7:00 p.m.",
            "friday 4:00 p.m.", "friday 5:00 p.m.",
            "saturday 8:30 a.m.", "saturday 9:30 a.m.",
        ])
    }

    @Test("Tuesday has no class before January 2027")
    func tuesday() throws {
        let choice = try #require(ClubChoice(plan: .delfin, slots: [ClassSlot(.tuesday, 19)]))
        #expect(choice.week(from: date(2026, 12, 26)).sessions.isEmpty)
        #expect(choice.week(from: monday).sessions.map(\.date) == [date(2027, 1, 12, 19)])
    }
}

@Suite("The week holds exactly what the athlete chose")
struct ClubWeek {

    @Test("Tiburón on Monday and Wednesday at 5:00 p.m. gives those two classes")
    func tiburonWeek() {
        let week = tiburon.week(from: monday)
        #expect(week.sessions.map(\.date) == [date(2027, 1, 11, 17), date(2027, 1, 13, 17)])
        #expect(week.sessions.map(\.clubClass) == [mondayAt5, wednesdayAt5])
        #expect(week.sessions.allSatisfy { $0.state == .planned && $0.blocks.isEmpty })
        #expect(!week.hasBlock)
    }

    @Test("A choice needs one real class per weekly session")
    func validation() {
        #expect(ClubChoice(plan: .tiburon, slots: [mondayAt5]) == nil)
        #expect(ClubChoice(plan: .delfin, slots: [mondayAt5, wednesdayAt5]) == nil)
        #expect(ClubChoice(plan: .delfin, slots: [ClassSlot(.monday, 6)]) == nil)
    }

    @Test("A class that is over is left out; one under way is not")
    func endedClass() {
        #expect(tiburon.week(from: date(2027, 1, 11, 17, 30)).sessions.count == 2)
        #expect(tiburon.week(from: date(2027, 1, 11, 18, 30)).sessions.map(\.clubClass) == [wednesdayAt5])
    }

    @Test("Home can name the next class on a later day")
    func nextClass() {
        let week = tiburon.week(from: monday)
        #expect(week.nextSession(after: monday, calendar: calendar)?.clubClass == wednesdayAt5)
        #expect(week.nextSession(after: date(2027, 1, 14), calendar: calendar) == nil)
    }
}

@Suite("Choosing classes never loses training")
struct ChoosingClasses {

    @Test("The sample week is put away, not shown beside real classes")
    func replacesSample() {
        var log = TrainingLog(currentWeek: sampleWeek)
        log.choose(tiburon, on: monday)
        #expect(log.clubChoice == tiburon)
        #expect(log.currentWeek.sessions.count == 2)
        #expect(log.pastWeeks == [sampleWeek])
    }

    @Test("Changing classes keeps the ones already recorded")
    func keepsRecorded() throws {
        var log = TrainingLog(currentWeek: sampleWeek)
        log.choose(tiburon, on: monday)
        let swum = log.currentWeek.sessions[0]
        log.setState(.completed, forSession: swum.id)

        // Still Monday, during the class that was just marked as done.
        let orca = try #require(ClubChoice(
            plan: .orca, slots: [mondayAt5, wednesdayAt5, ClassSlot(.friday, 16)]
        ))
        log.choose(orca, on: date(2027, 1, 11, 17, 45))

        #expect(log.currentWeek.sessions.map(\.clubClass) == orca.slots)
        #expect(log.currentWeek.sessions[0].id == swum.id)
        #expect(log.currentWeek.sessions[0].state == .completed)
        #expect(log.pastWeeks == [sampleWeek])
    }

    @Test("The choice survives a restart, and older files still open")
    func persistence() throws {
        var log = TrainingLog(currentWeek: sampleWeek)
        let before = try JSONEncoder().encode(log)
        #expect(!String(decoding: before, as: UTF8.self).contains("clubC"))
        #expect(try JSONDecoder().decode(TrainingLog.self, from: before) == log)

        log.choose(tiburon, on: monday)
        let after = try JSONEncoder().encode(log)
        #expect(try JSONDecoder().decode(TrainingLog.self, from: after) == log)
    }
}

@Suite("Contact goes to the club")
struct Contact {

    @Test("The message is encoded and tagged as coming from the app")
    func whatsApp() throws {
        let url = ClubContact.whatsApp(message: "¿Hay clase el lunes & martes?")
        #expect(url.absoluteString.hasPrefix("https://wa.me/50683731111?text="))
        let items = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(items == [URLQueryItem(name: "text", value: "¿Hay clase el lunes & martes? (APP)")])
    }
}
