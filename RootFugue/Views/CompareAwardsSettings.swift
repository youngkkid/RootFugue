import SwiftUI

struct CompareView: View {
    @EnvironmentObject private var model: FieldbookModel
    @State private var species: String?
    var speciesList: [String] {
        Dictionary(grouping: model.trials.map(\.species), by: { $0.lowercased() }).values.compactMap(\.first).sorted()
    }
    var body: some View {
        FieldPage {
            EditorialHeading(eyebrow: "02 / Evidence", title: "Compare media", summary: "Your recorded outcomes, side by side.")
            PaperBox {
                Picker("Plant species", selection: $species) {
                    Text("All species").tag(String?.none)
                    ForEach(speciesList, id: \.self) { Text($0).tag(Optional($0)) }
                }
                Text("Rooted means a first-roots milestone is recorded. Average days excludes trials without recorded roots.").font(.subheadline).foregroundStyle(Theme.forest)
            }
            let groups = Rules.compare(model.trials, species: species)
            if groups.isEmpty {
                FieldEmpty(icon: "chart.bar.xaxis", title: "No evidence to compare", message: "Start a trial, or select a different species. Record first roots to calculate an average.")
            } else {
                ForEach(groups) { group in
                    PaperBox {
                        HStack {
                            Label(group.medium.rawValue.uppercased(), systemImage: group.medium.icon).font(.headline).foregroundStyle(Theme.forest)
                            Spacer()
                            Text("\(group.rooted)/\(group.total) rooted").font(.subheadline.weight(.semibold))
                        }
                        GeometryReader { geo in
                            Capsule().fill(Theme.olive)
                            Capsule().fill(Theme.forest).frame(width: geo.size.width * CGFloat(group.rooted) / CGFloat(group.total))
                        }.frame(height: 8).accessibilityHidden(true)
                        Text(group.meanDays.map { $0.formatted(.number.precision(.fractionLength(0...1)).locale(Locale(identifier: "en_US"))) + " days to roots" } ?? "No rooted trials yet")
                            .font(.system(.title2, design: .serif, weight: .semibold)).foregroundStyle(Theme.ink)
                        Text("Active \(group.active) · Potted \(group.potted) · Lost \(group.lost)").font(.subheadline).foregroundStyle(Theme.forest)
                    }.accessibilityElement(children: .combine)
                }
            }
            Text("These measurements describe your trials. Differences may reflect plant species, conditions or timing, not the medium alone.").font(.footnote).foregroundStyle(Theme.forest)
        }.toolbar(.hidden, for: .navigationBar)
            .onChange(of: speciesList) { _, list in if let species, !list.contains(species) { self.species = nil } }
    }
}
struct AwardsView: View {
    @EnvironmentObject private var model: FieldbookModel
    var body: some View {
        FieldPage {
            EditorialHeading(eyebrow: "03 / Field honors", title: "Achievements", summary: "\(model.ledger.awards.count) of \(Award.allCases.count) earned.")
            ForEach(Award.allCases) { award in
                let earned = model.ledger.awards.contains(award)
                let progress = earned ? award.target : min(award.target, award.progress(model.trials))
                PaperBox {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: award.icon).font(.title2).frame(width: 42, height: 42).foregroundStyle(earned ? Theme.paper : Theme.forest).background(earned ? Theme.forest : Theme.olive, in: Circle()).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(award.rawValue).font(.system(.headline, design: .serif))
                            Text(award.detail).font(.subheadline).foregroundStyle(Theme.forest)
                            ProgressView(value: Double(progress), total: Double(award.target)).tint(Theme.forest)
                            Text(earned ? "Earned" : "\(progress) of \(award.target)").font(.caption.weight(.semibold)).foregroundStyle(earned ? Theme.forest : Theme.rust)
                        }
                        if earned { Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.forest).accessibilityHidden(true) }
                    }
                }.accessibilityElement(children: .combine)
            }
        }.toolbar(.hidden, for: .navigationBar)
    }
}
struct SettingsView: View {
    @EnvironmentObject private var model: FieldbookModel
    @AppStorage("inchUnits") private var inches = false
    @AppStorage("welcomeComplete") private var welcomeComplete = true
    @State private var confirm = false
    var body: some View {
        FieldPage {
            EditorialHeading(eyebrow: "04 / Fieldbook preferences", title: "Settings", summary: "Make this fieldbook your own.")
            PaperBox {
                FieldLabel(title: "Measurement")
                Toggle("Use inches", isOn: $inches).accessibilityIdentifier("inchUnits")
                Text(inches ? "Lengths are shown in inches." : "Lengths are shown in centimeters.").font(.subheadline).foregroundStyle(Theme.forest)
                Text("Your existing observations are not changed when units switch.").font(.footnote)
            }
            PaperBox {
                FieldLabel(title: "Your records")
                Label("\(model.trials.count) trials", systemImage: "leaf")
                Label("\(model.trials.reduce(0) { $0 + $1.observations.count }) observations", systemImage: "book")
                Divider()
                Text("Records are stored only on this device. RootFugue has no account, analytics or network connection. Delete individual trials from their detail screens.").font(.subheadline).foregroundStyle(Theme.forest)
            }
            PaperBox {
                FieldLabel(title: "Welcome guide")
                Button("Replay onboarding") { confirm = true }.frame(minHeight: 44).accessibilityIdentifier("replayWelcome")
                Text("Your trials and achievements will be kept.").font(.subheadline)
            }
            Text("RootFugue · The propagation fieldbook · v1.0").font(.footnote).foregroundStyle(Theme.forest)
        }.toolbar(.hidden, for: .navigationBar)
        .confirmationDialog("Replay the welcome guide?", isPresented: $confirm, titleVisibility: .visible) {
            Button("Replay onboarding") { welcomeComplete = false }
            Button("Cancel", role: .cancel) {}
        }
    }
}
#Preview { NavigationStack { CompareView() }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
#Preview { NavigationStack { AwardsView() }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
#Preview { NavigationStack { SettingsView() }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
