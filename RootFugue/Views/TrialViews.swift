import SwiftUI

struct TrialEditorView: View {
    @EnvironmentObject private var model: FieldbookModel
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Trial
    @State private var error: String?
    @State private var discard = false
    @State private var showValidation = false
    enum Field { case name, species, notes }
    @FocusState private var focus: Field?
    let existing: Trial?
    init(existing: Trial?) {
        self.existing = existing
        _draft = State(initialValue: existing ?? Trial(name: "", species: "", medium: .water, started: .now))
    }
    var changed: Bool { if let existing { return draft != existing }; return !draft.name.isEmpty || !draft.species.isEmpty || !draft.notes.isEmpty || draft.medium != .water || !Calendar.current.isDateInToday(draft.started) }
    var body: some View {
        NavigationStack {
            Form {
                Section("The cutting") {
                    TextField("Trial name", text: $draft.name).focused($focus, equals: .name).submitLabel(.next).onSubmit { focus = .species }.accessibilityIdentifier("trialName")
                    TextField("Plant species", text: $draft.species).focused($focus, equals: .species).submitLabel(.done).onSubmit { focus = nil }.accessibilityIdentifier("trialSpecies")
                    Picker("Medium", selection: $draft.medium) {
                        ForEach(Medium.allCases) { Text($0.rawValue).tag($0) }
                    }
                    DatePicker("Started", selection: $draft.started, in: ...Date.now, displayedComponents: .date)
                }
                Section("Initial conditions") {
                    TextField("Light, vessel, location…", text: $draft.notes, axis: .vertical).lineLimit(3...6).focused($focus, equals: .notes)
                }
                Section {
                    if let error { Text(error).foregroundStyle(Theme.rust).accessibilityIdentifier("validationError") }
                    Button("Save trial") { submit(fromToolbar: false) }.buttonStyle(PrimaryButton()).accessibilityIdentifier("saveTrial")
                }
            }
            .scrollContentBackground(.hidden).background(Theme.paper).scrollDismissesKeyboard(.interactively)
            .tint(Theme.forest)
            .navigationTitle(existing == nil ? "New trial" : "Edit trial")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { if changed { discard = true } else { dismiss() } } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { submit(fromToolbar: true) }.accessibilityIdentifier("saveTrialNavigation") }
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { focus = nil }.accessibilityIdentifier("keyboardDone") }
            }
            .confirmationDialog("Discard changes?", isPresented: $discard, titleVisibility: .visible) { Button("Discard", role: .destructive) { dismiss() }; Button("Keep editing", role: .cancel) {} }
            .interactiveDismissDisabled(changed)
            .alert("Check your trial", isPresented: $showValidation) { Button("OK") {} } message: { Text(error ?? "") }
        }
    }
    func submit(fromToolbar: Bool) {
        if let issue = model.upsert(draft) { error = issue; if fromToolbar { showValidation = true } }
        else { dismiss() }
    }
}
struct EntryEditorView: View {
    @EnvironmentObject private var model: FieldbookModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("inchUnits") private var inches = false
    @State private var draft: Observation
    @State private var measure: String
    @State private var error: String?
    @State private var discard = false
    @State private var showValidation = false
    enum Field { case note, measurement }
    @FocusState private var focus: Field?
    let trial: Trial
    let existing: Observation?
    let originalMeasure: String
    init(trial: Trial, existing: Observation?, inches: Bool) {
        self.trial = trial; self.existing = existing
        let obs = existing ?? Observation(date: .now, note: "", rootCM: nil)
        _draft = State(initialValue: obs)
        let initial = obs.rootCM.map { String(format: "%.3f", inches ? $0 / 2.54 : $0) } ?? ""
        originalMeasure = initial
        _measure = State(initialValue: initial)
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Observation") {
                    DatePicker("Date", selection: $draft.date, in: Rules.day(trial.started)...Date.now, displayedComponents: .date)
                    TextField("What changed?", text: $draft.note, axis: .vertical).lineLimit(3...6).focused($focus, equals: .note).accessibilityIdentifier("observationNote")
                    TextField(inches ? "Root length (in, optional)" : "Root length (cm, optional)", text: $measure).keyboardType(.decimalPad).focused($focus, equals: .measurement).accessibilityIdentifier("rootLength")
                }
                Section {
                    if let error { Text(error).foregroundStyle(Theme.rust).accessibilityIdentifier("validationError") }
                    Button("Save observation") { submit(fromToolbar: false) }.buttonStyle(PrimaryButton()).accessibilityIdentifier("saveObservation")
                }
            }
            .scrollContentBackground(.hidden).background(Theme.paper).scrollDismissesKeyboard(.interactively)
            .navigationTitle(existing == nil ? "New observation" : "Edit observation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { discard = true } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { submit(fromToolbar: true) }.accessibilityIdentifier("saveObservationNavigation") }
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { focus = nil }.accessibilityIdentifier("keyboardDone") }
            }
            .confirmationDialog("Discard changes?", isPresented: $discard, titleVisibility: .visible) { Button("Discard", role: .destructive) { dismiss() }; Button("Keep editing", role: .cancel) {} }
            .interactiveDismissDisabled()
            .alert("Check your observation", isPresented: $showValidation) { Button("OK") {} } message: { Text(error ?? "") }
        }
    }
    func submit(fromToolbar: Bool) {
        switch Rules.measurement(measure, original: originalMeasure, storedCM: existing?.rootCM, inches: inches) {
        case .value(let length): draft.rootCM = length
        case .invalid(let message): error = message; if fromToolbar { showValidation = true }; return
        }
        if let issue = model.saveObservation(draft, trialID: trial.id) { error = issue; if fromToolbar { showValidation = true } }
        else { dismiss() }
    }
}
struct StageEditorView: View {
    @EnvironmentObject private var model: FieldbookModel
    @Environment(\.dismiss) private var dismiss
    let trial: Trial
    @State private var stage: Stage
    @State private var date = Date.now
    @State private var error: String?
    init(trial: Trial) { self.trial = trial; _stage = State(initialValue: trial.stage.next.first ?? .lost) }
    var body: some View {
        NavigationStack {
            Form {
                Section("Stage change") {
                    Picker("Outcome", selection: $stage) {
                        ForEach(trial.stage.next, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    DatePicker("Date", selection: $date, in: Rules.day(trial.milestones.last?.date ?? trial.started)...Date.now, displayedComponents: .date)
                }
                Section {
                    if let error { Text(error).foregroundStyle(Theme.rust) }
                    Button("Record stage") {
                        if let issue = model.advance(stage, date: date, trialID: trial.id) { error = issue } else { dismiss() }
                    }.buttonStyle(PrimaryButton()).accessibilityIdentifier("recordStage")
                }
            }.scrollContentBackground(.hidden).background(Theme.paper)
            .navigationTitle("Record a milestone").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
    }
}
struct TrialDetailView: View {
    @EnvironmentObject private var model: FieldbookModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("inchUnits") private var inches = false
    let trialID: UUID
    @State private var editor = false
    @State private var adding = false
    @State private var editing: Observation?
    @State private var updateStage = false
    @State private var deleting = false
    @State private var undoing = false
    @State private var deleteEntry: Observation?
    @State private var problem: String?
    var body: some View {
        FieldPage {
            if let trial = model.trial(trialID) {
                EditorialHeading(eyebrow: trial.species + "  /  " + trial.medium.rawValue, title: trial.name, summary: "Started " + Rules.dateLabel(trial.started))
                StageBadge(stage: trial.stage)
                if !trial.notes.isEmpty { PaperBox { FieldLabel(title: "Initial conditions"); Text(trial.notes) } }
                FieldLabel(title: "Growth timeline")
                PaperBox {
                    timelineRow(stage: .cutting, date: trial.started)
                    ForEach(trial.milestones) { item in
                        Divider(); timelineRow(stage: item.stage, date: item.date)
                    }
                    if let days = trial.daysToRoots {
                        Divider(); Text("First roots after \(days) day\(days == 1 ? "" : "s").").font(.subheadline.weight(.semibold)).foregroundStyle(Theme.forest)
                    }
                    if !trial.stage.next.isEmpty {
                        Button { updateStage = true } label: { Label("Record next stage", systemImage: "plus.circle") }.buttonStyle(PrimaryButton()).accessibilityIdentifier("nextStage")
                    }
                    if !trial.milestones.isEmpty {
                        Button("Undo last stage", role: .destructive) { undoing = true }.frame(minHeight: 44)
                    }
                }
                FieldLabel(title: "Observations / \(trial.observations.count)")
                Button { adding = true } label: { Label("Add observation", systemImage: "square.and.pencil") }.buttonStyle(PrimaryButton()).accessibilityIdentifier("addObservation")
                if trial.observations.isEmpty {
                    FieldEmpty(icon: "book.closed", title: "Nothing observed yet", message: "Log a dated note, such as a new root or water change.")
                } else {
                    ForEach(trial.observations.sorted { $0.date > $1.date }) { obs in
                        PaperBox {
                            Text(Rules.dateLabel(obs.date)).font(.caption.weight(.semibold)).foregroundStyle(Theme.rust)
                            Text(obs.note)
                            if let length = obs.rootCM {
                                Text("Root length: " + (inches ? length/2.54 : length).formatted(.number.precision(.fractionLength(0...2)).locale(Locale(identifier: "en_US"))) + (inches ? " in" : " cm")).font(.subheadline).foregroundStyle(Theme.forest)
                            }
                            HStack {
                                Button("Edit") { editing = obs }.frame(minHeight: 44).accessibilityIdentifier("editObservation")
                                Spacer()
                                Button("Delete", role: .destructive) { deleteEntry = obs }.frame(minHeight: 44).accessibilityIdentifier("deleteObservation")
                            }.buttonStyle(.borderless)
                        }
                    }
                }
                Button("Delete trial", role: .destructive) { deleting = true }.frame(minHeight: 44).accessibilityIdentifier("deleteTrial")
            } else { FieldEmpty(icon: "leaf", title: "Trial not available", message: "Return to your fieldbook.") }
        }
        .navigationTitle("Trial").navigationBarTitleDisplayMode(.inline)
        .toolbar { if model.trial(trialID) != nil { ToolbarItem(placement: .primaryAction) { Button("Edit") { editor = true }.accessibilityIdentifier("editTrial") } } }
        .sheet(isPresented: $editor) { if let trial = model.trial(trialID) { TrialEditorView(existing: trial) } }
        .sheet(isPresented: $adding) { if let trial = model.trial(trialID) { EntryEditorView(trial: trial, existing: nil, inches: inches) } }
        .sheet(item: $editing) { obs in if let trial = model.trial(trialID) { EntryEditorView(trial: trial, existing: obs, inches: inches) } }
        .sheet(isPresented: $updateStage) { if let trial = model.trial(trialID) { StageEditorView(trial: trial) } }
        .confirmationDialog("Delete this trial and its observations?", isPresented: $deleting, titleVisibility: .visible) {
            Button("Delete trial", role: .destructive) { if model.delete(trialID) { dismiss() } }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Undo the most recent milestone?", isPresented: $undoing, titleVisibility: .visible) {
            Button("Undo stage", role: .destructive) { problem = model.undo(trialID: trialID) }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Delete this observation?", isPresented: Binding(get: { deleteEntry != nil }, set: { if !$0 { deleteEntry = nil } }), titleVisibility: .visible, presenting: deleteEntry) { obs in
            Button("Delete observation", role: .destructive) { problem = model.deleteObservation(obs.id, trialID: trialID); deleteEntry = nil }
            Button("Cancel", role: .cancel) { deleteEntry = nil }
        }
        .alert("Unable to update", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
            Button("OK") { problem = nil }
        } message: { Text(problem ?? "") }
    }
    func timelineRow(stage: Stage, date: Date) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: stage.icon).frame(width: 30, height: 30).foregroundStyle(Theme.forest).background(Theme.olive, in: Circle()).accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(stage.rawValue).font(.headline)
                Text(Rules.dateLabel(date)).font(.subheadline).foregroundStyle(Theme.forest)
            }
        }.accessibilityElement(children: .combine)
    }
}
#Preview { TrialEditorView(existing: nil).environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
#Preview { NavigationStack { TrialDetailView(trialID: UUID()) }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }

#Preview { EntryEditorView(trial: Trial(name: "Cutting", species: "Pothos", medium: .water, started: .now), existing: nil, inches: false).environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
#Preview { StageEditorView(trial: Trial(name: "Cutting", species: "Pothos", medium: .water, started: .now)).environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
