import SwiftUI
import WebKit
import UIKit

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
    @State private var policy: PolicyPresentation?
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
                Text("Records are stored only on this device. Root Fugue has no account or analytics. Reading the online privacy policy is optional. Delete individual trials from their detail screens.").font(.subheadline).foregroundStyle(Theme.forest)
            }
            PaperBox {
                FieldLabel(title: "Welcome guide")
                Button("Replay onboarding") { confirm = true }.frame(minHeight: 44).accessibilityIdentifier("replayWelcome")
                Text("Your trials and achievements will be kept.").font(.subheadline)
            }
            PaperBox {
                FieldLabel(title: "Privacy")
                Button { policy = .online } label: { Label("Privacy Policy", systemImage: "lock.shield").frame(minHeight: 44) }
                    .accessibilityIdentifier("privacyPolicy")
                Button("Read offline") { policy = .offline }.frame(minHeight: 44).accessibilityIdentifier("privacyOfflineEntry")
                Text("The online policy opens only on request.").font(.caption).foregroundStyle(Theme.forest)
            }
            Text("Root Fugue · The propagation fieldbook · v1.0").font(.footnote).foregroundStyle(Theme.forest)
        }.toolbar(.hidden, for: .navigationBar)

        .sheet(item: $policy) { choice in NavigationStack { AppPrivacyPolicyScreen(startOnline: choice == .online) } }
        .confirmationDialog("Replay the welcome guide?", isPresented: $confirm, titleVisibility: .visible) {
            Button("Replay onboarding") { welcomeComplete = false }
            Button("Cancel", role: .cancel) {}
        }
    }
}
#Preview { NavigationStack { CompareView() }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
#Preview { NavigationStack { AwardsView() }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }
#Preview { NavigationStack { SettingsView() }.environmentObject(FieldbookModel(repository: MemoryLedgerRepository(ledger: Ledger()))) }


private enum PolicyPresentation: String, Identifiable {
    case online, offline
    var id: String { rawValue }
}

private enum PolicyState: Equatable { case loading, online, offline, unavailable }

private struct PolicyRequest: Equatable {
    var online: Bool
    var serial = 0
}

private struct AppPrivacyPolicyScreen: View {
    @Environment(\.dismiss) private var dismiss
    @State private var request: PolicyRequest
    @State private var state: PolicyState = .loading

    init(startOnline: Bool) { _request = State(initialValue: PolicyRequest(online: startOnline)) }

    var body: some View {
        VStack(spacing: 0) {
            switch state {
            case .loading:
                HStack { ProgressView(); Text("Loading privacy policy…").font(.subheadline) }
                    .frame(maxWidth: .infinity).padding(10)
                    .accessibilityElement(children: .combine)
            case .online:
                HStack {
                    Label("Online policy", systemImage: "lock.shield").font(.caption)
                    Spacer()
                    Button("Read offline") { change(online: false) }.font(.subheadline)
                }.padding(12)
            case .offline:
                VStack(alignment: .leading, spacing: 6) {
                    Label("Offline policy copy", systemImage: "doc.text").font(.subheadline.weight(.semibold))
                    Text("The saved policy is available without a connection.").font(.caption)
                    Button("View online policy") { change(online: true) }.font(.subheadline.weight(.semibold))
                        .accessibilityIdentifier("privacyRetry")
                }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
                    .accessibilityIdentifier("privacyOffline")
            case .unavailable:
                VStack(alignment: .leading, spacing: 8) {
                    Text("Unable to display the privacy policy.").font(.headline)
                    Button("Retry offline") { change(online: false) }
                    Button("View online policy") { change(online: true) }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
            }
            PolicyWebView(request: request, state: $state)
                .opacity(state == .unavailable ? 0 : 1)
        }
        .background(Color(uiColor: .systemBackground))
        .foregroundStyle(Color(uiColor: .label))
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }.accessibilityIdentifier("privacyDone")
            }
        }
    }

    private func change(online: Bool) {
        state = .loading
        request = PolicyRequest(online: online, serial: request.serial + 1)
    }
}

private struct PolicyWebView: UIViewRepresentable {
    let request: PolicyRequest
    @Binding var state: PolicyState

    func makeCoordinator() -> Coordinator { Coordinator(state: $state) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.defaultWebpagePreferences.allowsContentJavaScript = false
        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.allowsBackForwardNavigationGestures = false
        web.accessibilityIdentifier = "privacyPolicyWebView"
        context.coordinator.begin(request, in: web)
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        if context.coordinator.lastRequest != request {
            context.coordinator.begin(request, in: web)
        }
    }

    @MainActor final class Coordinator: NSObject, WKNavigationDelegate {
        private var state: Binding<PolicyState>
        private let policyURL = URL(string: "https://youngkkid.github.io/ios-app-privacy-policies/root-fugue/")!
        var lastRequest: PolicyRequest?
        private var online = false
        private var currentNavigation: WKNavigation?
        private var generation = 0
        private var offlineAttempted = false

        init(state: Binding<PolicyState>) { self.state = state }

        func begin(_ request: PolicyRequest, in web: WKWebView) {
            generation += 1
            lastRequest = request
            online = request.online
            offlineAttempted = false
            currentNavigation = nil
            web.stopLoading()
            publish(.loading)
            if online {
                var policyRequest = URLRequest(url: policyURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 12)
                policyRequest.httpMethod = "GET"
                currentNavigation = web.load(policyRequest)
            } else {
                loadOffline(in: web)
            }
        }

        private func publish(_ value: PolicyState) {
            let epoch = generation
            DispatchQueue.main.async { [weak self] in
                guard let self, self.generation == epoch else { return }
                self.state.wrappedValue = value
            }
        }

        private func loadOffline(in web: WKWebView) {
            generation += 1
            online = false
            offlineAttempted = true
            currentNavigation = nil
            web.stopLoading()
            guard let data = NSDataAsset(name: "PrivacyPolicy"), let html = String(data: data.data, encoding: .utf8) else {
                publish(.unavailable)
                return
            }
            currentNavigation = web.loadHTMLString(html, baseURL: nil)
            publish(.offline)
        }

        private func fail(in web: WKWebView) {
            if online && !offlineAttempted { loadOffline(in: web) }
            else { publish(.unavailable) }
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url else { decisionHandler(.cancel); return }
            if online && url == policyURL && action.targetFrame?.isMainFrame == true {
                decisionHandler(.allow)
                return
            }
            if !online && url.absoluteString == "about:blank" && action.targetFrame?.isMainFrame == true {
                decisionHandler(.allow)
                return
            }
            // Only explicit user link taps may leave the in-app policy. Automatic redirects never leave it.
            if action.navigationType == .linkActivated && url.scheme?.lowercased() == "https" {
                decisionHandler(.cancel)
                UIApplication.shared.open(url)
                return
            }
            decisionHandler(.cancel)
            if online && action.targetFrame?.isMainFrame == true { loadOffline(in: webView) }
        }

        func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if !response.isForMainFrame { decisionHandler(.cancel); return }
            if !online { decisionHandler(.allow); return }
            guard response.response.url == policyURL,
                  let http = response.response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode),
                  response.canShowMIMEType else {
                decisionHandler(.cancel)
                loadOffline(in: webView)
                return
            }
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            guard navigation === currentNavigation else { return }
            publish(online ? .online : .offline)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            guard navigation === currentNavigation else { return }
            fail(in: webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            guard navigation === currentNavigation else { return }
            fail(in: webView)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            fail(in: webView)
        }
    }
}
