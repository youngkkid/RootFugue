import SwiftUI

struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = false
    var body: some View {
        ZStack {
            Theme.forest.ignoresSafeArea()
            VStack(spacing: 4) {
                BotanicalMark(tint: Theme.paper).frame(width: 132, height: 132)
                    .scaleEffect(revealed ? 1 : 0.86).opacity(revealed ? 1 : 0.3)
                Text("Root Fugue").font(.system(.largeTitle, design: .serif, weight: .semibold)).foregroundStyle(Theme.paper)
                Text("THE PROPAGATION FIELDBOOK").font(.caption.weight(.medium)).tracking(2).foregroundStyle(Theme.olive)
            }.padding()
        }
        .onAppear { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.65)) { revealed = true } }
        .accessibilityElement(children: .combine)
    }
}
struct WelcomeView: View {
    @EnvironmentObject private var model: FieldbookModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = 0
    let complete: () -> Void
    var body: some View {
        FieldPage {
            Text("ROOTFUGUE   /   0\(step + 1)").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(Theme.rust)
            BotanicalMark().frame(height: 155).frame(maxWidth: .infinity)
                .background(Theme.olive, in: RoundedRectangle(cornerRadius: 80))
            if step == 0 {
                EditorialHeading(eyebrow: "A fieldbook for cuttings", title: "Watch roots become a story.", summary: "Name a cutting, choose a medium and keep small dated observations as it grows.")
                PaperBox { Label("Start with one cutting.", systemImage: "scissors"); Text("Record what you actually see. Your entries stay on this device.").font(.subheadline) }
                Button("Continue") { withAnimation(reduceMotion ? nil : .easeInOut) { step = 1 } }.buttonStyle(PrimaryButton())
                    .accessibilityIdentifier("welcomeContinue")
            } else {
                EditorialHeading(eyebrow: "Your own field trials", title: "Learn from what grew.", summary: "Compare your water, soil, moss and LECA trials using your recorded rooting dates. No guesses, just your growing history.")
                PaperBox { Label("Build your own evidence.", systemImage: "chart.bar.xaxis"); Text("Every observation adds to your fieldbook.").font(.subheadline) }
                Button("Open Fieldbook", action: complete).buttonStyle(PrimaryButton()).accessibilityIdentifier("welcomeFinish")
                #if DEBUG
                if model.trials.isEmpty {
                    Button("Explore with sample data") { model.loadSamples(); complete() }.buttonStyle(.bordered)
                }
                #endif
                Button("Back") { withAnimation(reduceMotion ? nil : .easeInOut) { step = 0 } }.frame(minHeight: 44)
            }
        }
    }
}
#Preview { SplashView() }
#Preview { WelcomeView(complete: {}).environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
