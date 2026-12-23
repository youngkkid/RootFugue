import Foundation
import SwiftUI

protocol LedgerRepository {
    func load() throws -> Ledger
    func save(_ ledger: Ledger) throws
}
struct JSONLedgerRepository: LedgerRepository {
    let file: URL
    static var live: Self {
        let root = URL.applicationSupportDirectory.appending(path: "RootFugue", directoryHint: .isDirectory)
        return Self(file: root.appending(path: "ledger.json"))
    }
    func load() throws -> Ledger {
        guard FileManager.default.fileExists(atPath: file.path) else { return Ledger() }
        return try JSONDecoder().decode(Ledger.self, from: Data(contentsOf: file))
    }
    func save(_ ledger: Ledger) throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(ledger).write(to: file, options: .atomic)
    }
}
struct MemoryLedgerRepository: LedgerRepository {
    let ledger: Ledger
    func load() throws -> Ledger { ledger }
    func save(_ ledger: Ledger) throws {}
}
@MainActor
final class FieldbookModel: ObservableObject {
    @Published private(set) var ledger = Ledger()
    @Published var error: String?
    @Published private(set) var lastAward: Award?
    private let repository: LedgerRepository
    private var loadFailed = false
    init(repository: LedgerRepository = JSONLedgerRepository.live) {
        self.repository = repository
        do { ledger = try repository.load() }
        catch { loadFailed = true; self.error = "Your fieldbook could not be loaded. No records were overwritten." }
    }
    var trials: [Trial] { ledger.trials.sorted { $0.started > $1.started } }
    func trial(_ id: UUID) -> Trial? { ledger.trials.first { $0.id == id } }
    @discardableResult private func commit(_ update: (inout Ledger) -> Void) -> Bool {
        guard !loadFailed else { error = "Your fieldbook is unavailable. Reopen the app before making changes."; return false }
        var next = ledger
        update(&next)
        next.unlock()
        do {
            try repository.save(next)
            let earned = next.awards.subtracting(ledger.awards)
            ledger = next
            lastAward = Award.allCases.first { earned.contains($0) }
            return true
        } catch {
            self.error = "Could not save. Your previous records are unchanged."
            return false
        }
    }
    func clearAward() { lastAward = nil }
    func upsert(_ input: Trial) -> String? {
        if let issue = Rules.trialError(input) { return issue }
        var trial = input
        trial.name = Rules.clean(trial.name); trial.species = Rules.clean(trial.species); trial.started = Rules.day(trial.started)
        let success = commit { data in
            if let index = data.trials.firstIndex(where: { $0.id == trial.id }) { data.trials[index] = trial }
            else { data.trials.append(trial) }
        }
        return success ? nil : "Unable to save your trial."
    }
    func delete(_ id: UUID) -> Bool { commit { $0.trials.removeAll { $0.id == id } } }
    func saveObservation(_ input: Observation, trialID: UUID) -> String? {
        guard var trial = trial(trialID) else { return "This trial no longer exists." }
        if let issue = Rules.observationError(input, trial: trial) { return issue }
        var entry = input; entry.date = Rules.day(entry.date); entry.note = Rules.clean(entry.note)
        if let i = trial.observations.firstIndex(where: { $0.id == entry.id }) { trial.observations[i] = entry }
        else { trial.observations.append(entry) }
        return upsert(trial)
    }
    func deleteObservation(_ id: UUID, trialID: UUID) -> String? {
        guard var trial = trial(trialID) else { return "This trial no longer exists." }
        trial.observations.removeAll { $0.id == id }
        return upsert(trial)
    }
    func advance(_ stage: Stage, date: Date, trialID: UUID) -> String? {
        guard var trial = trial(trialID) else { return "This trial no longer exists." }
        if let issue = Rules.milestoneError(stage, date: date, trial: trial) { return issue }
        trial.milestones.append(Milestone(stage: stage, date: Rules.day(date)))
        return upsert(trial)
    }
    func undo(trialID: UUID) -> String? {
        guard var trial = trial(trialID), !trial.milestones.isEmpty else { return "There is no stage to undo." }
        trial.milestones.removeLast()
        return upsert(trial)
    }
    #if DEBUG
    func loadSamples() {
        guard ledger.trials.isEmpty else { return }
        _ = commit { $0 = Self.demoLedger }
    }
    static var demoLedger: Ledger {
        let start = Calendar.current.date(byAdding: .day, value: -13, to: .now) ?? .now
        let roots = Calendar.current.date(byAdding: .day, value: 6, to: start) ?? start
        var first = Trial(name: "Window cutting", species: "Pothos", medium: .water, started: start, notes: "Bright indirect light, glass jar.")
        first.milestones = [Milestone(stage: .roots, date: roots)]
        first.observations = [Observation(date: roots, note: "White root tips emerging.", rootCM: 1.8)]
        var ledger = Ledger(trials: [first, Trial(name: "Moss experiment", species: "Philodendron", medium: .moss, started: .now)])
        ledger.unlock(); return ledger
    }
    #endif
}
