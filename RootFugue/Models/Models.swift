import Foundation

enum Medium: String, CaseIterable, Codable, Identifiable {
    case water = "Water", soil = "Soil", moss = "Moss", leca = "LECA"
    var id: String { rawValue }
    var icon: String { switch self { case .water: "drop"; case .soil: "leaf.fill"; case .moss: "cloud"; case .leca: "circle.hexagongrid" } }
}
enum Stage: String, Codable, CaseIterable {
    case cutting = "Cutting", roots = "Roots", potted = "Potted", lost = "Lost"
    var icon: String { switch self { case .cutting: "scissors"; case .roots: "point.topleft.down.to.point.bottomright.curvepath"; case .potted: "leaf.fill"; case .lost: "minus.circle" } }
    var next: [Stage] { switch self { case .cutting: [.roots, .lost]; case .roots: [.potted, .lost]; case .potted, .lost: [] } }
}
struct Milestone: Identifiable, Codable, Equatable {
    var id = UUID()
    var stage: Stage
    var date: Date
}
struct Observation: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date
    var note: String
    var rootCM: Double?
}
struct Trial: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var species: String
    var medium: Medium
    var started: Date
    var notes: String = ""
    var observations: [Observation] = []
    var milestones: [Milestone] = []
    var stage: Stage { milestones.last?.stage ?? .cutting }
    var firstRoots: Date? { milestones.first(where: { $0.stage == .roots })?.date }
    var daysToRoots: Int? { firstRoots.map { Rules.days(from: started, to: $0) } }
    var earliestEntry: Date? { (observations.map(\.date) + milestones.map(\.date)).min() }
}
enum Award: String, CaseIterable, Codable, Identifiable {
    case firstCut = "First Cutting", notes = "Field Notes", roots = "First Roots", media = "Medium Mix", potted = "New Home", collector = "Field Collector"
    var id: String { rawValue }
    var target: Int {
        switch self { case .firstCut,.roots,.potted: 1; case .notes: 3; case .media: 2; case .collector: 5 }
    }
    var detail: String {
        switch self { case .firstCut: "Start your first trial"; case .notes: "Write three observations"; case .roots: "Record your first roots"; case .media: "Try two different media"; case .potted: "Record your first transplant"; case .collector: "Start five trials" }
    }
    var icon: String {
        switch self { case .firstCut: "scissors"; case .notes: "book.closed"; case .roots: "point.topleft.down.to.point.bottomright.curvepath"; case .media: "circle.lefthalf.filled"; case .potted: "leaf.fill"; case .collector: "tray.full" }
    }
    func progress(_ trials: [Trial]) -> Int {
        switch self {
        case .firstCut,.collector: trials.count
        case .notes: trials.reduce(0) { $0 + $1.observations.count }
        case .roots: trials.filter { $0.firstRoots != nil }.count
        case .media: Set(trials.map(\.medium)).count
        case .potted: trials.filter { $0.stage == .potted }.count
        }
    }
}
struct Ledger: Codable, Equatable {
    var trials: [Trial] = []
    var awards: Set<Award> = []
    mutating func unlock() {
        awards.formUnion(Award.allCases.filter { $0.progress(trials) >= $0.target })
    }
}
struct MediumStats: Identifiable, Equatable {
    var medium: Medium
    var total: Int
    var rooted: Int
    var potted: Int
    var lost: Int
    var active: Int
    var meanDays: Double?
    var id: Medium { medium }
}
enum Rules {
    static func dateLabel(_ date: Date) -> String { date.formatted(.dateTime.month(.abbreviated).day().year().locale(Locale(identifier: "en_US"))) }
    static func day(_ date: Date) -> Date { Calendar.current.startOfDay(for: date) }
    static func days(from: Date, to: Date) -> Int { Calendar.current.dateComponents([.day], from: day(from), to: day(to)).day ?? 0 }
    static func clean(_ text: String) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    static func trialError(_ trial: Trial, today: Date = .now) -> String? {
        if clean(trial.name).isEmpty || clean(trial.species).isEmpty { return "Enter a trial name and plant species." }
        if clean(trial.name).count > 60 || clean(trial.species).count > 60 { return "Names must be 60 characters or fewer." }
        if day(trial.started) > day(today) { return "The start date cannot be in the future." }
        if let earliest = trial.earliestEntry, day(trial.started) > day(earliest) { return "Start date cannot follow an existing entry." }
        if trial.notes.count > 1000 { return "Notes must be 1,000 characters or fewer." }
        return nil
    }
    enum LengthResult: Equatable { case value(Double?), invalid(String) }
    static func measurement(_ input: String, original: String, storedCM: Double?, inches: Bool) -> LengthResult {
        let input = clean(input)
        if input == original { return .value(storedCM) }
        if input.isEmpty { return .value(nil) }
        guard let value = Double(input.replacingOccurrences(of: ",", with: ".")), value.isFinite else {
            return .invalid("Enter a valid root length.")
        }
        guard value >= 0, value <= (inches ? 393.7 : 1000) else {
            return .invalid(inches ? "Choose a length from 0 to 393.7 in." : "Choose a length from 0 to 1,000 cm.")
        }
        return .value(inches ? value * 2.54 : value)
    }
    static func observationError(_ entry: Observation, trial: Trial, today: Date = .now) -> String? {
        if clean(entry.note).isEmpty || entry.note.count > 500 { return "Enter a note between 1 and 500 characters." }
        if day(entry.date) < day(trial.started) || day(entry.date) > day(today) { return "Choose a date between the cutting date and today." }
        if let length = entry.rootCM, !length.isFinite || length < 0 || length > 1000 { return "Enter a root length from 0 to 1,000 cm (393.7 in)." }
        return nil
    }
    static func milestoneError(_ stage: Stage, date: Date, trial: Trial, today: Date = .now) -> String? {
        guard trial.stage.next.contains(stage) else { return "This transition is not available." }
        guard day(date) >= day(trial.milestones.last?.date ?? trial.started), day(date) <= day(today) else { return "Choose a date between the last stage and today." }
        return nil
    }
    static func compare(_ trials: [Trial], species: String? = nil) -> [MediumStats] {
        let chosen = trials.filter { species == nil || $0.species.caseInsensitiveCompare(species ?? "") == .orderedSame }
        return Medium.allCases.compactMap { medium in
            let group = chosen.filter { $0.medium == medium }
            guard !group.isEmpty else { return nil }
            let days = group.compactMap(\.daysToRoots)
            return MediumStats(medium: medium, total: group.count, rooted: days.count, potted: group.filter { $0.stage == .potted }.count, lost: group.filter { $0.stage == .lost }.count, active: group.filter { $0.stage == .cutting || $0.stage == .roots }.count, meanDays: days.isEmpty ? nil : Double(days.reduce(0,+)) / Double(days.count))
        }
    }
}
