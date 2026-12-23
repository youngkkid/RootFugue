import XCTest
@testable import RootFugue

final class LedgerTests: XCTestCase {
    func date(_ offset: Int) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: Rules.day(.now))! }
    func testComparisonUsesOnlyRecordedRoots() {
        var first = Trial(name: "A", species: "Pothos", medium: .water, started: date(-20))
        first.milestones = [.init(stage: .roots, date: date(-15))]
        var second = Trial(name: "B", species: "pothos", medium: .water, started: date(-20))
        second.milestones = [.init(stage: .roots, date: date(-11)), .init(stage: .potted, date: date(-2))]
        let third = Trial(name: "C", species: "Pothos", medium: .water, started: date(-8))
        let other = Trial(name: "D", species: "Fern", medium: .moss, started: date(-2))
        let result = Rules.compare([first,second,third,other], species: "Pothos").first!
        XCTAssertEqual(result.total, 3)
        XCTAssertEqual(result.rooted, 2)
        XCTAssertEqual(result.meanDays, 7)
        XCTAssertEqual(result.potted, 1)
        XCTAssertEqual(result.active, 2)
        XCTAssertNil(Rules.compare([other]).first?.meanDays)
        XCTAssertTrue(Rules.compare([other], species: "Rose").isEmpty)
    }
    func testValidationAndTransition() {
        var trial = Trial(name: " ", species: "Pothos", medium: .water, started: date(-5))
        XCTAssertNotNil(Rules.trialError(trial))
        trial.name = "A"
        XCTAssertNil(Rules.trialError(trial))
        XCTAssertNotNil(Rules.milestoneError(.potted, date: date(-2), trial: trial))
        XCTAssertNotNil(Rules.milestoneError(.roots, date: date(1), trial: trial))
        XCTAssertNil(Rules.milestoneError(.roots, date: date(-1), trial: trial))
        trial.milestones.append(Milestone(stage: .roots, date: date(-1)))
        XCTAssertNotNil(Rules.milestoneError(.potted, date: date(-2), trial: trial))
        XCTAssertNil(Rules.milestoneError(.potted, date: date(0), trial: trial))
        XCTAssertNotNil(Rules.observationError(Observation(date: date(-6), note: "Root", rootCM: 1), trial: trial))
        XCTAssertNotNil(Rules.observationError(Observation(date: date(0), note: "Root", rootCM: -1), trial: trial))
        XCTAssertNil(Rules.observationError(Observation(date: date(0), note: "Root", rootCM: 1), trial: trial))
    }
    func testUnchangedMeasurementPreservesExactCentimeters() {
        XCTAssertEqual(Rules.measurement("393.701", original: "393.701", storedCM: 1000, inches: true), .value(1000))
        XCTAssertEqual(Rules.measurement("1.235", original: "1.235", storedCM: 1.234567, inches: false), .value(1.234567))
        XCTAssertEqual(Rules.measurement("1", original: "", storedCM: nil, inches: true), .value(2.54))
        XCTAssertEqual(Rules.measurement("", original: "1", storedCM: 1, inches: false), .value(nil))
        if case .invalid = Rules.measurement("394", original: "", storedCM: nil, inches: true) {} else { XCTFail("Out-of-range inch value accepted") }
    }
    @MainActor func testPersistenceAwardsAndDeletion() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("ledger.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let repo = JSONLedgerRepository(file: url)
        let model = FieldbookModel(repository: repo)
        var trial = Trial(name: "New", species: "Fern", medium: .moss, started: date(-4))
        XCTAssertNil(model.upsert(trial))
        XCTAssertTrue(model.ledger.awards.contains(.firstCut))
        let observation = Observation(date: date(-2), note: "Growing", rootCM: 2.54)
        XCTAssertNil(model.saveObservation(observation, trialID: trial.id))
        XCTAssertNil(model.advance(.roots, date: date(-2), trialID: trial.id))
        XCTAssertEqual(model.trial(trial.id)?.stage, .roots)
        let reloaded = FieldbookModel(repository: repo)
        XCTAssertEqual(reloaded.trial(trial.id)?.observations.first?.rootCM, 2.54)
        XCTAssertTrue(reloaded.ledger.awards.contains(.roots))
        trial = reloaded.trial(trial.id)!
        trial.name = "Renamed"
        XCTAssertNil(reloaded.upsert(trial))
        XCTAssertNil(reloaded.undo(trialID: trial.id))
        XCTAssertEqual(reloaded.trial(trial.id)?.stage, .cutting)
        XCTAssertNil(reloaded.deleteObservation(observation.id, trialID: trial.id))
        XCTAssertTrue(reloaded.trial(trial.id)?.observations.isEmpty ?? false)
        XCTAssertTrue(reloaded.delete(trial.id))
        let final = FieldbookModel(repository: repo)
        XCTAssertTrue(final.trials.isEmpty)
        XCTAssertTrue(final.ledger.awards.contains(.firstCut))
        XCTAssertTrue(final.ledger.awards.contains(.roots))
    }
}
