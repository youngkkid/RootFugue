import SwiftUI

@main
struct RootFugueApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model: FieldbookModel
    init() {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-rf-ui-test") {
            let file = URL.applicationSupportDirectory.appending(path: "RootFugue-ui-tests/ledger.json")
            if args.contains("-rf-ui-reset") { try? FileManager.default.removeItem(at: file) }
            _model = StateObject(wrappedValue: FieldbookModel(repository: JSONLedgerRepository(file: file)))
            return
        }
        #endif
        _model = StateObject(wrappedValue: FieldbookModel())
    }
    @AppStorage("welcomeComplete") private var welcomeComplete = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var splash = true
    var body: some Scene {
        WindowGroup {
            ZStack {
                if splash {
                    SplashView()
                        .transition(.opacity)
                } else if !welcomeComplete {
                    WelcomeView {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { welcomeComplete = true }
                    }
                } else {
                    FieldTabs()
                }
            }
            .environmentObject(model)
            .environment(\.locale, Locale(identifier: "en_US"))
            .tint(Theme.forest)
            .preferredColorScheme(.light)
            .task {
                guard splash else { return }
                #if DEBUG
                if ProcessInfo.processInfo.arguments.contains("-rf-reset-welcome") { welcomeComplete = false }
                #endif
                try? await Task.sleep(for: .milliseconds(reduceMotion ? 100 : 900))
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) { splash = false }
            }
            .alert("Fieldbook unavailable", isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) {
                Button("OK") { model.error = nil }
            } message: { Text(model.error ?? "") }
        }
    }
}
