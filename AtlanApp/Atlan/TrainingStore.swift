//
//  TrainingStore.swift
//  Atlan
//
//  The one training week every root reads. Home, Plan, and History used to be
//  given separate copies, so a session finished from Home was recorded nowhere.
//

import Foundation
import Observation
import OSLog
import AtlanCore

@MainActor
@Observable
final class TrainingStore {
    /// One per process, so a redraw never reads the file again.
    static let shared = TrainingStore()

    private(set) var log: TrainingLog

    var week: TrainingWeek { log.currentWeek }

    @ObservationIgnored private let file: TrainingLogFile
    private static let logger = Logger(
        subsystem: "com.atlanperformance.atlan", category: "training-log"
    )

    init(file: TrainingLogFile = .standard) {
        self.file = file
        var saved: TrainingLog?
        do {
            saved = try file.load()
        } catch {
            Self.logger.error("Saved training could not be read: \(error)")
            do {
                try file.setAside()
            } catch {
                Self.logger.error("The unreadable file could not be set aside: \(error)")
            }
        }
        log = saved ?? TrainingLog(currentWeek: TodayModel.sampleWeek())
        if saved == nil { save() }
        refresh()
    }

    /// Called whenever the app comes forward: it may have been days.
    func refresh() {
        // Sample content until a real plan source exists.
        if log.startNewWeekIfNeeded(on: .now, makeWeek: { TodayModel.sampleWeek() }) {
            save()
        }
    }

    func record(_ state: Session.State, for session: Session) {
        log.setState(state, forSession: session.id)
        save()
    }

    func replaceWeek(with week: TrainingWeek) {
        log.currentWeek = week
        save()
    }

    private func save() {
        do {
            try file.save(log)
        } catch {
            Self.logger.error("Training could not be saved: \(error)")
        }
    }
}

extension TrainingLogFile {
    static let standard = TrainingLogFile(
        url: .applicationSupportDirectory.appending(path: "training-log.json")
    )
}
