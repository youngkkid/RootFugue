import SwiftUI

struct FieldTabs: View {
    @EnvironmentObject private var model: FieldbookModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var awardTask: Task<Void, Never>?
    var body: some View {
        TabView {
            NavigationStack { DashboardView() }.tabItem { Label("Fieldbook", systemImage: "book") }
            NavigationStack { TrialsView() }.tabItem { Label("Trials", systemImage: "leaf") }
            NavigationStack { CompareView() }.tabItem { Label("Compare", systemImage: "chart.bar.xaxis") }
            NavigationStack { AwardsView() }.tabItem { Label("Awards", systemImage: "seal") }
            NavigationStack { SettingsView() }.tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(Theme.forest)
        .overlay(alignment: .top) {
            if let award = model.lastAward {
                HStack {
                    Image(systemName: "seal.fill").accessibilityHidden(true)
                    Text("Earned: " + award.rawValue).font(.subheadline.weight(.semibold))
                    Spacer()
                    Button { model.clearAward() } label: { Image(systemName: "xmark").padding(8) }.accessibilityLabel("Dismiss achievement")
                }
                .padding(10).background(Theme.forest, in: RoundedRectangle(cornerRadius: 12)).foregroundStyle(Theme.paper).padding()
                .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: model.lastAward)
        .onChange(of: model.lastAward) { _, award in
            awardTask?.cancel()
            guard award != nil else { return }
            awardTask = Task { @MainActor in
                try? await Task.sleep(for: .seconds(4))
                if !Task.isCancelled { model.clearAward() }
            }
        }
    }
}
struct DashboardView: View {
    @EnvironmentObject private var model: FieldbookModel
    @State private var creating = false
    var body: some View {
        FieldPage {
            EditorialHeading(eyebrow: "The propagation fieldbook", title: "Root Fugue", summary: "Small cuttings. Real observations.")
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("CURRENTLY GROWING").font(.caption.weight(.semibold)).tracking(1.5)
                        Text("\(model.trials.filter { $0.stage == .cutting || $0.stage == .roots }.count)").font(.system(.largeTitle, design: .serif, weight: .bold)).accessibilityLabel("\(model.trials.filter { $0.stage == .cutting || $0.stage == .roots }.count) active trials")
                        Text("active field trials").font(.subheadline)
                    }
                    Spacer(minLength: 5)
                    BotanicalMark(tint: Theme.paper).frame(width: 94, height: 94)
                }
                Rectangle().fill(Theme.olive.opacity(0.4)).frame(height: 1)
                HStack(spacing: 16) {
                    Label("\(model.trials.filter { $0.firstRoots != nil }.count) rooted", systemImage: "leaf")
                    Spacer()
                    Label("\(model.ledger.awards.count) awards", systemImage: "seal")
                }.font(.caption.weight(.medium))
            }.padding(20).foregroundStyle(Theme.paper).background(Theme.forest, in: UnevenRoundedRectangle(topLeadingRadius: 26, bottomLeadingRadius: 6, bottomTrailingRadius: 26, topTrailingRadius: 6))
            Button { creating = true } label: { Label("Start a new trial", systemImage: "plus") }.buttonStyle(PrimaryButton()).accessibilityIdentifier("newTrial")
            FieldLabel(title: "Recently started")
            if model.trials.isEmpty {
                FieldEmpty(icon: "scissors", title: "Your fieldbook is blank.", message: "Begin with a cutting from a familiar plant. Add observations as you go.")
            } else {
                ForEach(model.trials.prefix(3)) { trial in
                    NavigationLink { TrialDetailView(trialID: trial.id) } label: { TrialRow(trial: trial) }.buttonStyle(.plain)
                }
            }
            PaperBox {
                FieldLabel(title: "Field note")
                Text("Try only one change at a time.").font(.system(.title2, design: .serif, weight: .semibold))
                Text("Recording the same species across different media makes your own results easier to compare.").font(.subheadline)
            }
        }.toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $creating) { TrialEditorView(existing: nil) }
    }
}
struct TrialsView: View {
    @EnvironmentObject private var model: FieldbookModel
    @State private var filter: Stage?
    @State private var sortNewest = true
    @State private var creating = false
    var results: [Trial] {
        let chosen = model.trials.filter { filter == nil || $0.stage == filter }
        return sortNewest ? chosen : Array(chosen.reversed())
    }
    var body: some View {
        FieldPage {
            EditorialHeading(eyebrow: "01 / Growing archive", title: "Field trials", summary: "Every cutting has a history.")
            PaperBox {
                Picker("Stage", selection: $filter) {
                    Text("All stages").tag(Stage?.none)
                    ForEach(Stage.allCases, id: \.self) { Text($0.rawValue).tag(Optional($0)) }
                }.pickerStyle(.menu)
                Toggle("Newest first", isOn: $sortNewest)
            }
            Button { creating = true } label: { Label("New trial", systemImage: "plus") }.buttonStyle(PrimaryButton()).accessibilityIdentifier("newTrial")
            if results.isEmpty {
                FieldEmpty(icon: "leaf", title: filter == nil ? "No trials yet" : "No matching trials", message: filter == nil ? "Start a cutting to create your first record." : "Try choosing All stages.")
            } else {
                ForEach(results) { trial in
                    NavigationLink { TrialDetailView(trialID: trial.id) } label: { TrialRow(trial: trial) }.buttonStyle(.plain)
                }
            }
        }.toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $creating) { TrialEditorView(existing: nil) }
    }
}
#Preview { NavigationStack { DashboardView() }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
#Preview { NavigationStack { TrialsView() }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
