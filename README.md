# RootFugue

RootFugue is a private botanical fieldbook for plant propagation. It lets growers record a cutting, track milestones and observations, compare measured outcomes by propagation medium and earn meaningful local achievements. It never claims predictions or causal superiority of any medium.

## Run
Open `RootFugue.xcodeproj` in Xcode, choose the shared **RootFugue** scheme and an iPhone simulator. The deployment target is iOS 18.0, tested with Xcode 27.3 SDK; only newer simulator runtimes are installed on the development Mac. On physical device choose your own development team. Bundle ID `com.fablebanyan.rootfugue`; display name Root Fugue.

```sh
xcodebuild -project RootFugue.xcodeproj -scheme RootFugue -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/rootfugue-debug CODE_SIGNING_ALLOWED=NO build
xcodebuild -project RootFugue.xcodeproj -scheme RootFugue -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/rootfugue-release CODE_SIGNING_ALLOWED=NO build
```

Debug includes an explicit sample data button on the final onboarding page. The production build has no sample population, test storage mode or demo button. For a clean first launch use a dedicated simulator; never remove an actual user's records. The Debug UI acceptance suite uses its own isolated ledger. For manual clean Release checks use a new/dedicated simulator.

## Tests
Select a simulator and use Product → Test. Unit tests cover rules, method comparisons, persistence, stage changes, achievements, measurement conversions and deletion. The Debug UI smoke exercises onboarding, validation, trial creation, relaunch, observation and navigation; the Release-only UI test verifies no sample button and an empty first-launch fieldbook. Run the Release-only test on a freshly installed app:
```sh
xcodebuild -project RootFugue.xcodeproj -scheme RootFugue -configuration Release -destination 'platform=iOS Simulator,id=<DEDICATED_SIMULATOR>' -only-testing:RootFugueUITests/RootFugueUITests/testReleaseWelcomeStartsEmpty -derivedDataPath /tmp/rootfugue-release-test CODE_SIGNING_ALLOWED=NO ENABLE_TESTABILITY=YES test
```

## Structure
- `Models`: Codable domain model and deterministic validation/comparison rules.
- `ViewModels`: transaction-based ObservableObject, repository abstraction, atomic local JSON.
- `Views`: editorial botanical design system, navigation, forms, welcome, timeline, statistics and settings.
- `RootFugueTests`, `RootFugueUITests`: automated checks.
- `SPEC.md`: individual acceptance criteria; `QA.md`: actual verification results.

Local data is stored in Application Support; preferences use UserDefaults. The privacy manifest declares the app's UserDefaults purpose. Core functionality is offline; the optional Privacy Policy viewer can request its public HTTPS page. No ads, account, third-party SDKs, hidden features or requested permissions. Encryption flag matches this dependency-free app. The app icon is an original AI-designed vector composition rendered locally as an opaque 1024×1024 PNG; the separate generated bitmap was not installed because the file transfer to the Mac failed.

## Privacy policy
Settings opens an in-app WKWebView at https://youngkkid.github.io/ios-app-privacy-policies/root-fugue/ only after an explicit selection. Read offline opens the byte-identical bundled policy without a network request. Failed navigation falls back to the local policy and allows retry. Website storage is nonpersistent, content JavaScript disabled, and only explicit HTTPS link taps may open the system browser. Core app records stay local; no account or tracking.
