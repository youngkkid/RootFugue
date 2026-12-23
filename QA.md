# RootFugue QA report — 23 Dec 2026

## Configuration and release identity
- Xcode 27.3 (27C47), SDK 27.3, deployment target iOS 18.0.
- Product **RootFugue**, exact bundle identifier `com.fablebanyan.rootfugue`.
- Simulator run: iPhone 17e (iOS 26.5); independent compact QA iPhone SE and XR-sized QA iPhone 11 (iOS 26.5).
- Unsigned generic-device Release build completed. Its actual app plist reports MinimumOSVersion 18.0, iPhoneOS, RootFugue display name, correct bundle ID and ITSAppUsesNonExemptEncryption=false. PrivacyInfo.xcprivacy present. Production binary inspected for debug/sample literals: none found. No distribution/signing or App Store submission attempted.
- Installed icon is an original AI-designed vector illustration rendered as opaque 1024×1024 PNG; sips verified width, height and no alpha. Alternative bitmap generation was not installed because transfer failed.

## Developer verification
| Check | Result |
|---|---|
| Debug simulator compilation | PASS |
| Release simulator compilation (corrected UI version) | PASS |
| Unsigned generic iPhone Release, current final source | PASS |
| Unit: comparison with 5/9-day rooting records | PASS |
| Unit: chronology, transition and entry validation | PASS |
| Unit: persistent edits/deletion, stage undo, award retention | PASS |
| Unit: unchanged precision at 1000 cm boundary; conversion/invalid inch input | PASS |
| Debug UI current delivery version | PASS — 1 UI test, 36.511 s; four unit tests also passed; zero failures. |
| Release clean first launch (corrected compile preceding English format refinement) | PASS — no sample button and empty fieldbook, actual UI test |
| Release source/production binary debug literals | PASS — explicit DEBUG guards and no sample/test literals in compiled final device app |

The earlier corrected Debug test run passed four unit and one UI test after keyboard and measurement changes. A later parallel simulator delivery attempt was blocked at launch/preflight by CoreSimulator Busy / simulator launch denied, not an observed app crash. It is preserved in `QA/evidence/parallel-simulator-launch-denied.log`. The final sequential retry passed on the unchanged delivery source after the other QA simulators shut down; no source change was needed to resolve the launch denial.

## Independent verification
Separate QA agent used its own test harness and simulator devices, and reviewed source/screenshots. Source and runtime checks are distinguished here.

- XR-sized iPhone 11: **PASS**, corrected Release clean onboarding, absent sample button, empty fieldbook, all five tab screens, normal text sizing. Evidence: `Independent-XR-Release.xcresult`, named XR screenshots.
- Compact iPhone SE: initial test identified a keyboard obstruction with bottom Save. Corrected app passed create via always-visible navigation Save, relaunch, rename, Roots stage, observation create and edit. Edited note was persisted; an assertion assumed appended text instead of actual caret insertion at the beginning, so the harness did not complete remaining assertions. No defect was found in persisted note. Named corrected SE screenshots and QA logs saved.
- Large Dynamic Type: independent QA screenshot of the compact-device layout observed. Full accessibility and VoiceOver pass has not been performed.
- Unit preference persistence, populated Compare, and deletion were not fully completed by the independent UI harness. Developer unit tests confirm model logic and deletion persistence; developer UI test navigates Compare, Awards and Settings.
- No actual iOS 18 simulator/runtime installed. The iOS 18 deployment target builds, but runtime testing has only been done on iOS 26.5. Do not treat compile compatibility as iOS 18 runtime confirmation.

## Defects and corrections
1. Measurement editor rounded the display representation of existing root length; untouched Save could alter precise storage or reject a valid 1000 cm at its inch-conversion boundary. Moved conversion/validation into model rules; unchanged input preserves the original exact stored centimeters. Added passing dedicated unit regression.
2. Compact SE keyboard could obstruct bottom Save. Added focused fields, explicit keyboard Done, interactive scroll dismissal, visible navigation Save in both editors, and error alerts on toolbar validation. Corrected UI smoke and independent compact interaction exercise passed.
3. Final refinement: explicitly English locale and date/number formatting independent of device's preferred language. Final serial test rerun passed on the current source.

## Evidence
`QA/evidence`: named screenshots from independent actual runtime sessions, selected XCTest result bundles and build/test logs. No build product or DerivedData is included in the project. Synthetic QA records were isolated from normal app data.

Repository packaging: QA evidence (logs, screenshots and result bundles) is retained locally under `QA/` and intentionally excluded from public source control.

## iPhone-only destination compatibility — 2026-12-23
- Xcode build settings verified for the app target in Debug and Release: TARGETED_DEVICE_FAMILY = 1 (iPhone), SUPPORTED_PLATFORMS = iphoneos iphonesimulator, SUPPORTS_MACCATALYST = NO, SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD = NO, SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD = NO. Original bundle ID and iOS 18.0 deployment target retained.
- Exact intended revision: simulator Release build **PASS**; unsigned generic iPhone Release build **PASS**; both generated Info.plist UIDeviceFamily = [1]. No native iPad destination is declared. Xcode can list iPad as an executable compatibility destination even for an iPhone-only app.
- Independent compatibility check, iPad Air 11-inch (M4), iOS 26.5 simulator: exact unmodified Release app installed, launched and relaunched alive; core interaction flow **PASS** (24.551s): trial creation with keyboard, displayed trial, relaunch, Compare and Settings. No crash observed in these paths.
- A nonfatal SwiftUI keyboard "Invalid frame dimension (negative or non-finite)" warning was logged; interaction and relaunch passed. Not an observed crash.
- This is simulator compatibility smoke/interaction testing, not native iPad layout validation, exhaustive crash assurance, physical iPad testing, an iOS 18 runtime run (not installed), or App Store review. Temporary build and test outputs are not added to source control.

## Display name and Settings Privacy Policy — 2026-12-23
- Exact intended source: Debug simulator, Release simulator and unsigned generic iPhone Release builds **PASS**. Built display name Root Fugue; original bundle identifier, iOS 18.0 deployment target and UIDeviceFamily [1] verified.
- Independent iOS 26.5 simulator UI check **PASS** (36.980s): opened Privacy Policy from Settings, verified automatically loaded bundled document and explicit Read offline path, closed the sheet and relaunched without a crash. Online entry fell back to the bundled policy on this simulator network; live in-app network delivery was not demonstrated. The exact public HTTPS endpoint separately returned HTTP 200 on standard TLS; bundled asset matches published policy bytes.
- No physical device or iOS 18 runtime run, App Store review, or exhaustive network-failure testing is claimed.
