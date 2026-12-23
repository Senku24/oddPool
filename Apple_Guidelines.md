# Apple_Guidelines.md — Apple rules OddPool must follow

> Reference for every agent. Researched 2026-12-21 from Apple's App Review Guidelines, Human Interface Guidelines (Widgets, Live Activities), ActivityKit documentation and App Store Connect upcoming-requirements notices.
> Apple changes these rules often. Items marked **[verify]** must be re-checked against developer.apple.com at the start of Phase 10 (release prep). When you re-check, update the date above.

Primary sources:
- App Review Guidelines — https://developer.apple.com/app-store/review/guidelines/
- Human Interface Guidelines — https://developer.apple.com/design/human-interface-guidelines/
- HIG Widgets — https://developer.apple.com/design/human-interface-guidelines/widgets
- HIG Live Activities — https://developer.apple.com/design/human-interface-guidelines/live-activities
- ActivityKit — https://developer.apple.com/documentation/activitykit
- WidgetKit strategy — https://developer.apple.com/documentation/widgetkit/developing-a-widgetkit-strategy/
- Privacy manifest files — https://developer.apple.com/documentation/bundleresources/privacy-manifest-files
- Upcoming requirements — https://developer.apple.com/news/upcoming-requirements/

---

## 1 / Build and submission requirements

| Requirement | OddPool decision |
| ----------- | ---------------- |
| Since **2026-04-28**, uploads must be built with **Xcode 26 or later** and the **iOS 26 SDK** | Build with current stable Xcode 26.x. **[verify]** whether a newer SDK minimum has been announced for 2027 |
| Deployment target is independent of SDK | iOS **17.0** minimum (brief). Use `#available` for newer APIs/styling |
| Apps must use public APIs only and run on the currently shipping OS (2.5.1) | No private APIs. Test on the current iOS release |
| Self-contained bundle; no downloaded executable code (2.5.2) | All logic ships in the binary |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` in Info.plist (we use no encryption beyond the OS) |
| Builds must be tested on device for crashes before submission (2.1) | Phase 7 + 10 device verification |
| Liquid Glass (iOS 26 design language) is adopted automatically by system controls when built with the iOS 26 SDK | Keep tab bar, toolbars, sheets native. Do not paint custom opaque bar backgrounds. Apple's temporary opt-out key (`UIDesignRequiresCompatibility`) is not a long-term option — **do not rely on it** |

---

## 2 / App Review Guidelines that apply to OddPool

| Guideline | What it says (summary) | What we do |
| --------- | ---------------------- | ---------- |
| **1.4.1 / 1.4.5** Physical harm | Health/fitness claims get scrutiny; don't urge activities that risk harm | No exercise prescription, no intensity-equivalence claims. Deck advises reviewing before swimming; no use of phone in water |
| **1.5** Developer information | Support URL with an easy way to contact you | Static support page with contact email (P10-02). In the app, Settings has an "Email support" button: 1.5 asks for a way to get in touch, not for the address to be shown (read 2026-12-22) |
| **2.1** App completeness | Final build, no placeholder text/art, working URLs, tested on device | Definition of done in `plan.md` §11 |
| **2.3** Accurate metadata | Description, screenshots, previews reflect the real app | Screenshots from the real app only |
| **2.3.3** Screenshots | Show the app in use, not just title art/splash | 5-frame sequence from `app.md` §09 |
| **2.3.7** Name & keywords | Unique name, **≤ 30 characters**, no keyword stuffing, no competitor names, subtitle with no unverifiable claims | "OddPool: Swim Converter" (23 chars) / "Adapt sets to any pool length". Never mention SwimSet, PoolCard etc. in metadata |
| **2.3.8** Metadata for all audiences | Icons/screenshots suitable for 4+ | Comic style is family-friendly |
| **2.3.10** Platform focus | No other platforms' names/imagery | iOS only in all copy |
| **2.3.12** What's New | Describe significant changes | Write real release notes |
| **2.4.1** iPad | iPhone apps should run on iPad when possible | Decision pending (`plan.md` §15 Q4). If iPhone-only, the app still runs in iPhone compatibility mode on iPad — test it once |
| **2.4.2** Power efficiency | No excessive battery/heat/disk writes | Debounced autosave; no continuous animation; no widget polling |
| **2.5.4** Background | Background modes only for intended purposes | No background modes |
| **2.5.9** System behavior | Don't alter standard switches/UI behaviors | Native controls; standard gestures |
| **2.5.14** Recording user activity | Explicit consent for recording | We record nothing |
| **2.5.16** Widgets | Widgets must relate to app content and functionality | Widgets show the pinned plan only; the Live Activity shows the current set of a started workout only |
| **4.5.3** No spam | Don't use Live Activities or notifications for marketing or spam | The Live Activity shows the workout only, with no promotions (§6A) |
| **4.5.4** Push | Apps must not require push notifications to function | We use no push at all; the Live Activity is updated locally (§6A) |
| **4.1** Copycats | Original ideas, no copied UI/name/icon | Original comic style and mascot Flip |
| **4.2** Minimum functionality | Must be useful and "app-like" | Converter, saved plans, deck, export, widgets, pace |
| **4.2.3** Standalone | Works without other apps or downloads | Fully offline |
| **4.10** Built-in capabilities | Don't monetize OS features | Free app, no monetization |
| **5.1.1(i)** Privacy policy | Link in App Store Connect **and inside the app** | Settings → Privacy policy link (P8-02, P10-02) |
| **5.1.1(ii–iv)** Consent & minimization | Collect only what's needed; respect permissions | We collect nothing and request no permissions |
| **5.1.1(v)** Account sign-in | Don't require login if no account features | No login at all |
| **5.1.2** Data use/sharing | No sharing without permission; ATT for tracking | No tracking, no ATT prompt needed |
| **5.1.3** Health data | Strict rules for HealthKit/fitness data | We don't use HealthKit or Motion & Fitness |
| **5.2.1** Intellectual property | Use only material you own/license | All art original; app name availability checked |
| **5.2.4** Apple endorsement | Don't imply Apple endorses the app | No Apple logos/claims in metadata |

---

## 3 / App Store Connect metadata checklist (Phase 10)

- [x] (Text ready; the name is confirmed when the app record is created.) App name ≤ 30 chars, subtitle ≤ 30 chars, keywords field (100 **bytes**) — no trademarks or competitor names.
- [x] Privacy policy URL (required for all apps) and support URL. Live.
- [ ] **App Privacy ("nutrition label")**: answer **Data Not Collected**. Verified against the 1.0.0 archive, 2026-12-22.
- [ ] **Accessibility Nutrition Labels**: declare only features actually supported and tested (VoiceOver, Larger Text, Dark Interface, Differentiate Without Color, Sufficient Contrast, Reduced Motion). List read 2026-12-22: also Voice Control, Captions, Audio Descriptions. What to claim: `docs/release/app-store-connect.md`.
- [ ] Age rating questionnaire (updated system with 4+, 9+, 13+, 16+, 18+). OddPool expects **4+**. Read 2026-12-22: "Health or Wellness Topics" gives 9+ and means self-care or exercise advice, which we do not give.
- [ ] **Regulated medical device status:** required since 2026-03-26 for new Health & Fitness apps in the EEA, UK and U.S. Answer No.
- [ ] **EU trader status:** required before a new app is submitted. The owner decides.
- [x] Category: **Health & Fitness** first, **Utilities** second (owner, 2026-12-22). Avoid medical framing.
- [x] Screenshots: large Dynamic Island (1320 × 2868 px) and medium (1206 × 2622 px), no transparency. Made in `docs/release/screenshots/`. From April 2027 Apple also asks for iPhone Duo screenshots for apps built with the iOS 27.1 SDK or later.
- [x] Review notes: no login needed; steps in `docs/release/store-metadata.md`.
- [x] Copyright "2026 Nixon Paul", version 1.0.0, build 1. What's New is not offered for a first version.
- [ ] Never upload or invite testers without explicit owner authorization.

---

## 4 / Privacy manifest (`PrivacyInfo.xcprivacy`)

Required in **each target that uses a Required Reason API** (app **and** widget extension). Missing entries cause automatic upload rejection (ITMS-91053).

| Key | Value for OddPool |
| --- | ----------------- |
| `NSPrivacyTracking` | `false` |
| `NSPrivacyTrackingDomains` | empty |
| `NSPrivacyCollectedDataTypes` | empty (no data collected) |
| `NSPrivacyAccessedAPITypes` | see below |

Required Reason APIs we expect to touch:

| API category | Why we use it | Reason code |
| ------------ | ------------- | ----------- |
| `NSPrivacyAccessedAPICategoryUserDefaults` | Settings (units, haptics, reduced effects), hints, and when to ask for a rating, in the app container | `CA92.1` (app-only access) |
| `NSPrivacyAccessedAPICategoryUserDefaults` | Only if we ever use App Group `UserDefaults` (plan prefers a JSON file instead) | `1C8F.1` |
| `NSPrivacyAccessedAPICategoryFileTimestamp` | Only if we read file modification dates (e.g. recovery file listing) | `C617.1` (files in app container / App Group) |

Rules:
- Audit with Xcode's **Generate Privacy Report** on the archive before every upload.
- If code starts using another Required Reason API (disk space, system boot time, active keyboards), add it in the same commit with the correct reason code. **[verify]** codes against Apple's current list.
- We ship no third-party SDKs, so no SDK manifests/signatures are needed.

---

## 5 / Human Interface Guidelines — what applies

### 5.1 Layout and navigation
- Use a native **`TabView`** for Convert / Saved / Pace; Settings as a toolbar button; Deck full screen. Keep hierarchy shallow.
- Respect **safe areas**, the Dynamic Island and the Home indicator. Don't put controls under system bars.
- Support **portrait** everywhere and **landscape in Deck** (brief).
- **Launch screen** should look like the first screen (Convert) without content — not a branded splash.
- Content must adapt from iPhone SE (375 pt wide) to Pro Max (440 pt wide).

### 5.2 Typography
- System font **SF Pro Rounded** via `.fontDesign(.rounded)`; heavy weight with **monospaced (tabular) digits** for numbers.
- Support **Dynamic Type** for all text, up to accessibility sizes (AX5). Use text styles (`.largeTitle`, `.headline`, `.body`) scaled from the design tokens, not fixed sizes. At large sizes, stack layouts instead of truncating. Never truncate a number into a different-looking number.

### 5.3 Color and contrast
- Body text ≥ **4.5:1**, large text and essential graphics ≥ **3:1**. Check both light and dark appearances and **Increase Contrast**.
- Never convey meaning with colour alone (changed values also get an outline/badge text; Start/Far get labels and arrows).
- Support **Dark Mode** (Night canvas, Paper text).

### 5.4 Motion
- Animations explain state (lane resolve, strategy change, save stamp). Keep them short; honour **Reduce Motion** with crossfades/static endpoints.
- No flashing, no endless bouncing, never delay controls behind animation.

### 5.5 Interaction and controls
- Minimum hit target **44 × 44 pt** (Deck buttons 56 pt per brief).
- Destructive actions use `.destructive` role and confirmation dialogs; offer undo where possible.
- Haptics: use system feedback (`.sensoryFeedback`) sparingly — success on save/pin only; respect the in-app haptics toggle.
- Use **SF Symbols** for standard glyphs (share, settings, trash) so they adapt to weight and accessibility.

### 5.6 Accessibility (must ship)
- **VoiceOver**: every control labelled; lane illustration has a text equivalent ("Ends at the far wall after 3 lengths"); combine stat tiles into meaningful elements; announce strategy changes.
- **Dynamic Type**, **Bold Text**, **Reduce Motion**, **Reduce Transparency**, **Increase Contrast**, **Differentiate Without Color**, **Smart Invert** (mark illustrations `accessibilityIgnoresInvertColors`).
- Units read in full ("metres", "yards", "lengths") via accessibility labels.

### 5.7 App icon
- Provide a **1024 × 1024** full-bleed master, no transparency, **no baked rounded corners** (the system applies the mask).
- iOS 26: build the icon in **Icon Composer** with layers so the system can render **default, dark, clear and tinted** appearances. Keep the design legible at small sizes. **[verify]** current Icon Composer requirements.

### 5.8 Sharing and files
- Share the PNG through the system share sheet via `UIActivityViewController` with `excludedActivityTypes = [.saveToCameraRoll]` (ADR 0003). The system "Save Image" action needs `NSPhotoLibraryAddUsageDescription`, which we never add, and `ShareLink` can't exclude it.
- Saving stays possible through Save to Files, Copy and Print. Provide a preview. Clean temp files.
- [x] Info.plist has no `NSPhotoLibrary*` keys; the share sheet shows no Save Image action. (Tests, P6. iOS 27 also hides Save Image by itself when the usage string is missing.)

### 5.9 Settings
- In-app Settings for app preferences; don't send people to the Settings app for basic options.
- Provide a clear "Erase all local data" with confirmation.

### 5.10 Onboarding and launching

- No onboarding screens, launch alert or permission prompt: Convert opens on the sample, and at most four short hints appear once, inline (`design/onboarding/onboarding-plan.md` §2 has the Apple sources).
- Hints never cover controls, never point at the Dynamic Island, and can always be dismissed.

---

## 6 / Widgets (HIG + WidgetKit)

- **Purpose:** simple idea tied to the app's main purpose — the pinned plan's totals. Don't replicate the app icon.
- **Glanceable:** essential info at a glance; balance density. One piece of info in `systemSmall` ("60 lengths").
- **Brand thoughtfully:** brand colours and Flip silhouette, but never at the cost of the data. No logo needed.
- **Deep link to the right place:** `widgetURL` → `oddpool://deck/<uuid>` or `oddpool://summary/<uuid>`; invalid/stale → Saved with explanation.
- **Updates:** widgets don't update in real time. Our data is static between edits, so use a single timeline entry with `.never` policy and call `WidgetCenter.shared.reloadAllTimelines()` (or `reloadTimelines(ofKind:)`) after pin/edit/delete/reset.
- **No continuous animation**, no second-by-second updates. Data-change transitions only (≤ 2 s per HIG).
- **Rendering modes:** support **full colour**, **accented** (tinted Home Screen) and **vibrant** (Lock Screen). Mark accent elements with `.widgetAccentable()`. Use `widgetRenderingMode` to adapt. Draw a single-colour Flip silhouette; rely on hierarchy, not colour.
- **iOS 17+:** every widget must declare `.containerBackground(for: .widget)`; respect system margins (`contentMarginsDisabled` only if intentional).
- **Lock Screen families** (`accessoryRectangular`, `accessoryCircular`) have system-controlled shapes; keep text short, use compact distance formats rather than truncating.
- **Privacy:** never show private pool names or notes. Show a neutral fallback when data is unavailable while locked.
- **Previews:** realistic gallery preview data (clearly sample); never invented data outside previews.
- **VoiceOver labels** with expanded units ("60 lengths, 1,200 metres, finish at start wall").
- Label totals as **planned**, never live progress.

---

## 6A / Live Activities (workout in the Dynamic Island and on the Lock Screen, ADR 0004)

Sources, read 2026-12-21:
- HIG Live Activities — https://developer.apple.com/design/human-interface-guidelines/live-activities
- ActivityKit — https://developer.apple.com/documentation/activitykit
- Displaying live data with Live Activities — https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities
- App Review Guidelines 4.5.3, 4.5.4, 2.5.16

### What Apple requires
- **Every presentation:** compact leading and trailing, minimal, expanded, and Lock Screen.
  - The Lock Screen view also appears as a banner on iPhones without a Dynamic Island, in StandBy (scaled 2×), in the Apple Watch Smart Stack, on CarPlay (buttons disabled) and in the Mac menu bar.
  - Design for all of them at once. Don't assume the Dynamic Island.
- **Sizes (pt):**
  - 393 pt iPhones:
    - Compact: about 52.33 × 36.67 per side.
    - Minimal: 36.67–45 × 36.67.
    - Expanded and Lock Screen: 371 wide, 84–160 high.
  - 430/440 pt iPhones: 408 wide.
  - When another app shares the island (`isDynamicIslandLimitedInWidth`), the minimal view gets only a 28 pt circle.
  - Images must not exceed the presentation size, or the activity won't start.
- **Background:** the Dynamic Island is always black, so don't paint a background there. Tint the key line to match. A custom background is allowed only on the Lock Screen, and it must work in light, dark and StandBy Night Mode (red tint).
- **Content:**
  - Large, heavy text.
  - Only what changes during the task.
  - No sensitive data. People can see the Lock Screen.
  - Don't repeat the app icon or name as decoration.
- **Interaction:**
  - At most one interactive element, built as a `Button` or `Toggle` backed by an App Intent (`LiveActivityIntent`).
  - Tapping elsewhere opens the app at the matching screen.
  - Don't draw attention to the Dynamic Island from inside the app.
- **Updates:**
  - Update only when content changes. Alert only for essential events.
  - Animations last at most 2 s, and nothing animates on Always-On.
  - Live Activities can't use the network. The app updates them through ActivityKit, and push updates are optional (4.5.4: push must not be required).
- **Lifecycle:**
  - Start when people begin the task, and offer an in-app off switch.
  - End immediately when the task ends; a custom dismissal can keep the final state for a while (we use 15 min).
  - The system ends an activity after 8 h active plus up to 4 h on the Lock Screen.
- **App Review:**
  - 4.5.3: no marketing, ads or spam in Live Activities.
  - 2.5.16: the activity must relate to the app's real content.

### OddPool decisions
| Topic | Decision |
| ----- | -------- |
| What it tracks | The current **Deck set**, one set at a time (app.md §04). No timers, no pace, no coaching |
| Presentations | Compact: goggles + "2/5". Minimal: progress ring with the set number. Expanded and Lock Screen: name, "10 × 40 m", "Part 2/5", lengths, end wall, mini lane, next set |
| Button | One: "Next part" ("Done" on the last) via `LiveActivityIntent`, which runs in the app's process. The app stays the only writer |
| Start / end | Starts on "Start workout" if Settings → "Show workout on Lock Screen" is on (default on). Ends on Done or End workout with a 15 min "Workout done" summary |
| Alerts | None. Updates are silent, so notch iPhones show it on the Lock Screen only |
| Privacy | No pool names or notes. "Hide names" shows "Part 2" instead |
| Info.plist | `NSSupportsLiveActivities = YES`. No `NSSupportsLiveActivitiesFrequentUpdates`, no push entitlement |
| Permissions | None. Live Activities need no notification permission. People can also turn them off in iOS Settings → OddPool |
| Motion | Set number rolls 200 ms, mini lane redraws 600 ms, labels cross-fade 180 ms; Reduce Motion swaps values |
| Accessibility | One VoiceOver label per presentation: "Part 2 of 5, Free. 10 times 40 metres, 2 lengths each. Ends at the start wall." Button label "Next part". Text scales with Dynamic Type within Apple's size limits |

- [ ] Compact, minimal, expanded and Lock Screen views built and checked on a physical iPhone with a Dynamic Island **and** one without.
- [ ] Limited-width minimal view (28 pt) checked with two Live Activities running.
- [ ] StandBy and Night Mode checked; nothing animates on Always-On.
- [ ] Next part from the Lock Screen advances Deck when the app is in the background; Done ends the activity. (Simulator: works, also with the app closed. Device check: P7-07.)
- [ ] Turning the Settings toggle off ends any running activity.
- [ ] No pool names or notes appear; hide-names setting verified.
- [x] Info.plist has `NSSupportsLiveActivities` and no push or notification keys.

---

## 7 / Data storage and App Groups

- Store user data in **Application Support** (not Documents, not Caches) so it is backed up but not exposed in Files.
- Share only the widget snapshot through the **App Group container**; same App Group ID provisioned on both targets.
- Use atomic writes; mark nothing for iCloud sync (offline app, no CloudKit).
- File protection: default (`completeUntilFirstUserAuthentication`) so the widget can read after first unlock.

---

## 8 / Release flow (owner-gated)

1. Archive Release build with Xcode 26+.
2. Generate Privacy Report; confirm manifest matches.
3. Validate the archive in Organizer.
4. **Owner approval** → upload to App Store Connect → internal TestFlight.
5. Five-swimmer test (`app.md` §02) before external testing or review submission.
6. Submit for review only on owner instruction.

---

## 9 / Agent checklist (copy into PR/task summaries when relevant)

- [ ] No new permissions, network calls or third-party code.
- [ ] Privacy manifest updated if a Required Reason API was added.
- [ ] Dynamic Type, VoiceOver, Reduce Motion, Dark Mode, contrast checked for UI changes.
- [ ] Hit targets ≥ 44 pt (Deck 56 pt).
- [ ] Widgets: rendering modes, `containerBackground`, deep link validated, no private data.
- [ ] Live Activity: all four presentations, one button, silent updates, ends on Done, off switch works (§6A).
- [ ] System chrome left native (Liquid Glass).
- [ ] No metadata/marketing claims about training intensity or health outcomes.
