# RootFugue — Individual specification

- Bundle ID: com.fablebanyan.rootfugue; display name: Root Fugue; iOS 18+, SwiftUI/MVVM; core functionality offline; English.
- Audience: houseplant growers who propagate cuttings and want to learn which medium works for their own plants.
- Flow: create a named cutting and select species/method/date → add observations → record first roots and transplant/failure → compare recorded outcomes by method → plan another trial.
- Distinctive feature: propagation field trials with chronological milestone timeline and a method comparison computed entirely from user's own records, not purported predictions or claimed botanical advice.
- No account, tracking, ads, or remote configuration. The optional Privacy Policy viewer is the only online feature.

## Screens
| Screen | Purpose | Actions | States |
|---|---|---|---|
| Fieldbook | editorial dashboard, live counts, recent trials | Create, open trial | clear first-cutting empty state |
| Trials | sortable list of named experiments, stage filtering | create, select, filter | no matching trials |
| Trial editor | name, species, method, start date and notes | save / cancel | required fields, chronological constraints |
| Trial Detail | species/title, current stage, timeline, notes | edit, add observation, advance/undo milestone, delete trial | first observation invitation |
| Observation editor | date, root length optional, notes | create/edit/delete | validation for notes and measurement |
| Compare | methods and measured results | filter species, compare trial counts/roots/days | no records / no rooted trials |
| Achievements | six meaningful milestones with progress | inspect progress | locked state |
| Settings | units, data count, replay welcome, privacy | toggle centimeters/inches; replay onboarding | persistent units |

## Data and rules
Trial: UUID, trimmed name and species (1–60 chars), propagation method (Water, Soil, Moss, LECA), start date not future, notes <=1000 chars, observations and milestones. First stage Cutting is implicit at start date. Stage progression Cutting → Roots → Potted or Cutting/Roots → Lost. No further stage from Potted/Lost; undo removes newest milestone only. Dates are calendar-day normalized, not before previous milestone/start or after today. Edited start cannot be after a stored observation/milestone. Observations: date >= start and <= today, optional nonnegative root length <=1000 cm, or if units inches <=393.7, note 1–500 chars. Store measurement in cm; conversion only for presentation. Deleting trial confirms and removes related data. Editing or deleting observation updates derived counts. Store local JSON atomically in Application Support; UserDefaults for simple onboarding/units.
Compare filters exact species labels ignoring case; groups all selected trials by method, includes counts started/rooted (root milestone exists), mean calendar days from cut to first roots, potted/lost/active counts. No mean if no rooted trial. Ledger is descriptive; no causal or prediction claims. Example: water trials rooted on day 5 and day 9 plus active yields mean 7, 2/3 rooted. Milestones and achievements update transactionally. Unlock once: First Cutting (1 trial), Field Notes (3 observations), First Roots (1 rooted), Medium Mix (2 methods), New Home (1 potted), Field Collector (5 trials). After deletion/undo, unlocked achievements remain earned.
Debug demo only via explicit last welcome button; Release starts empty. Onboarding replay doesn't erase data.

## Design direction
Botanical editorial field journal: paper ivory #F4EDD9 background, deep forest #174838, dark ink #182D24, rust #B74D37 accent, muted olive #DCE2BD. Large serif editorial title, small uppercase tracking labels, fine rules, curved illustrated sprout and restrained asymmetrical composition. Dark forest card contrasts with cream. Default native tab and detail navigation, no duplicate nav bars. DynamicType, accessible targets, ReduceMotion. Splash animated leaf/root emblem with opacity and transform. Onboarding two slides: name the cutting, observe evidence, compare results. App icon full-bleed opaque 1024×1024 paper and botanical etched cutting/root.
## Acceptance
- AC-01: clean Release onboarding finishes empty; no demo button.
- AC-02: create valid trial; relaunch shows record.
- AC-03: blank name/species, invalid start/milestone date or root length does not save; shows actionable error.
- AC-04: edit trial/observation, restart, delete with confirmation, restart; persisted and correctly removed.
- AC-05: creation unlocks First Cutting; deleting trial does not relock; unlocked persists.
- AC-06: two rooted water trials with days 5 and 9 and one active → 3 started, 2 rooted, mean 7; empty group and none rooted shows no mean.
- AC-07: compact and large layouts, accessibility font sizes, no hidden controls; test screen sizes available.
- AC-08: Debug and Release builds, unit tests and UI flow, privacy manifest.
- AC-09: stage chronological transition, failure and undo; no future milestone; comparison updates immediately.
- AC-10: units switch to inches, persists, converted measurements consistent.

## Privacy policy
Settings opens an in-app WKWebView at https://youngkkid.github.io/ios-app-privacy-policies/root-fugue/ only after an explicit selection. Read offline opens the byte-identical bundled policy without a network request. Failed navigation falls back to the local policy and allows retry. Website storage is nonpersistent, content JavaScript disabled, and only explicit HTTPS link taps may open the system browser. Core app records stay local; no account or tracking.
