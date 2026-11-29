# HouseReminders Project Journal

A running record of every step in building HouseReminders: what we did, what we decided, and why. Newest steps go at the bottom. The specs in [`specs/`](../specs/) are the source of truth for *what* the app must do; this journal records *how we got there*.

**Last updated:** 2026-11-29

## Contents

1. [Step 1: Discovery](#step-1-discovery-2026-11-22)
2. [Step 2: Choosing a sync backend](#step-2-choosing-a-sync-backend-2026-11-22)
3. [Step 3: Initial plan](#step-3-initial-plan-2026-11-22)
4. [Step 4: Adopting Spec Driven Development](#step-4-adopting-spec-driven-development-2026-11-22)
5. [Step 5: Project language](#step-5-project-language-2026-11-22)
6. [Step 6: Project requirements](#step-6-project-requirements-2026-11-22)
7. [Step 7: Project design](#step-7-project-design-2026-11-22)
8. [Step 8: Project roadmap](#step-8-project-roadmap-2026-11-22)
9. [Step 9: Stage 01 requirements, first draft](#step-9-stage-01-requirements-first-draft-2026-11-22)
10. [Step 10: Stage 01 requirements, section-by-section review](#step-10-stage-01-requirements-section-by-section-review-2026-11-25)
11. [Step 11: Stage 01 design](#step-11-stage-01-design-2026-11-25)
12. [Step 12: Stage 01 tasks](#step-12-stage-01-tasks-2026-11-25)
13. [Step 13: Stage 01 implementation](#step-13-stage-01-implementation-2026-11-25)
14. [Step 14: Stage 02 requirements](#step-14-stage-02-requirements-2026-11-29)
15. [Step 15: Stage 02 design](#step-15-stage-02-design-2026-11-29)
16. [Step 16: Stage 02 tasks](#step-16-stage-02-tasks-2026-11-29)
17. [Step 17: Stage 02 implementation](#step-17-stage-02-implementation-2026-11-29)
18. [Current status](#current-status)

---

## Step 1: Discovery (2026-11-22)

**Goal:** understand what the app should be before writing anything.

**Starting point found in the repo**
- Xcode project `HouseReminders` (iOS 26.2, SwiftUI, bundle id `CA.HouseReminders`).
- A prototype `AppView.swift` with a hard-coded list of chores ("Lavar a louça", "Varrer a casa", "Passear com o cachorro de manhã"…) and a "Deseja pegar essa tarefa?" confirmation dialog. It shares one `showGetterPopup` flag across all rows, so tapping one row can show the wrong dialog.
- An `Example/` folder with a SwiftData "Moments" template (hexagon layout, `DataContainer`, `Moment` model).

**Questions asked and answers**

| Topic | Answer |
|---|---|
| How the two phones share data | Shared iCloud at first (later changed, see Step 2) |
| Main chore flow | Available → **Claim** → **Complete** |
| Do chores repeat? | Yes, each chore has a frequency |
| What to track about who did what | History with date/time **and** a points scoreboard |
| Notifications | None in v1 |
| Points per chore | Every chore is worth 1 point |
| Claimed but not done | The person can **release** it; no automatic timeout |
| Tabs | Today / Mine / Scoreboard / Settings |
| Scoreboard period | Week by default, with month and all-time filters |
| Who manages chores | Both members, equally |
| Template folder `Example/` | Remove it |

## Step 2: Choosing a sync backend (2026-11-22)

**Problem:** sharing data between two Apple IDs through iCloud (CloudKit) needs a paid Apple Developer Program account (US$99/year). The owner chose not to pay.

**Consequences explained**
- No CloudKit.
- Apps installed from Xcode with a free Apple ID expire after 7 days and must be reinstalled.

**Decisions**
- **Backend:** Firebase Firestore on the free plan (real-time sync, works without a paid Apple account). Supabase was considered and rejected (less mature Swift SDK, projects pause after a week idle).
- **Login:** Firebase anonymous auth plus a name. One member creates the "house", the other joins with a 6-character invite code. Email/password was offered; anonymous was chosen for simplicity. Known trade-off: the identity can be lost if the app is deleted.

## Step 3: Initial plan (2026-11-22)

A first implementation plan was written and approved, covering the Firestore data model (`houses`, `members`, `chores`, `completions`, `inviteCodes`), a rough file structure, and 7 implementation stages. It was later superseded by the spec-driven approach (Steps 4–8), which refined every part of it.

## Step 4: Adopting Spec Driven Development (2026-11-22)

**Decision:** no code is written without an approved spec.

**Format chosen:** Requirements / Design / Tasks (Kiro style). Alternatives offered: GitHub Spec Kit, or one file per spec.

**Workflow chosen:** one project-wide spec now, then **one stage spec at a time**, written right before that stage is implemented.

**What was set up** in [`specs/README.md`](../specs/README.md):
- Folder layout: `specs/00-project/` plus `specs/NN-name/` per stage, each with `requirements.md`, `design.md` and `tasks.md`.
- Stage workflow: requirements → review → design → review → tasks → review → implement → close-out.
- Conventions: requirement IDs (`R1.1`, stage-prefixed `S01-R1.1`), acceptance criteria in EARS format (WHEN / WHILE / IF…THEN / SHALL), spec changes before code changes, a change log in every spec, and open questions resolved before approval.

## Step 5: Project language (2026-11-22)

- First decision: English for everything.
- Refined by the owner while reviewing the requirements (NFR2): **specs, code, comments and commit messages in English; UI text in Portuguese (pt-BR)**.

## Step 6: Project requirements (2026-11-22)

**File:** [`specs/00-project/requirements.md`](../specs/00-project/requirements.md) · **Status:** Approved

**Contents**
- Vision, users (two equal members, no admin) and a glossary (House, Chore, Available, Claim, Release, Complete, Completion, Due date).
- **R1** Joining: name + color, create house or join with code, errors for invalid code and full house, skip onboarding on later launches, no account needed.
- **R2** Managing chores: create, edit, delete; daily / weekly / every N days; history survives deletion; suggested chores on house creation.
- **R3** Claim / release / complete: confirmation dialog, only one winner on simultaneous claims, only the claimer can release or complete, next due date counted from the day of completion.
- **R4** Today and Mine tabs, changes visible to the partner within 5 seconds.
- **R5** Scoreboard: 1 point per completion, week (starting Monday) / month / all time, history newest first.
- **R6** Settings: invite code, members, edit own name and color, chore management.
- **NFR1–NFR6**: iOS 26.2 + SwiftUI, language rule, Firebase free plan, members-only access, offline behavior, unit tests for date and scoreboard logic.
- Out of scope for v1: notifications, different points per chore, assigning chores, leaving houses, account recovery, other platforms.

**Open questions resolved**

| Question | Decision |
|---|---|
| Member limit | Exactly 2 per house (R1.7, R1.8) |
| Completing a chore early | Allowed from "Upcoming" (R3.7) |
| Editing a chore's frequency | Recalculate from the last completion (R2.8) |
| Member colors | Each member picks one during onboarding (R1.1, R6.3) |

## Step 7: Project design (2026-11-22)

**File:** [`specs/00-project/design.md`](../specs/00-project/design.md) · **Status:** Approved

**Key points**
- **Architecture:** Views → `HouseStore` (`@Observable`) → `HouseRepository` protocol (Firestore implementation for the app, in-memory one for tests and previews). Pure Swift domain layer for due dates, chore status, scoreboard and invite codes.
- **Tech:** SwiftUI, Observation, Swift Concurrency, Firebase via SPM (`FirebaseAuth`, `FirebaseFirestore`), Swift Testing.
- **Rules:** chore status (mine / partner / available / upcoming) is derived, never stored; completions keep a copy of the chore title; Monday-first weeks in the device time zone; invite codes skip look-alike characters (0/O, 1/I/L).
- **Operations:** create house, join house, claim, release and complete run as Firestore transactions to prevent conflicts.
- Security rules sketch, screen table with pt-BR labels, error messages, testing strategy, and decisions D1–D7.

**Open question resolved**
- Firestore transactions don't work offline. Decision: those actions **require a connection** and show "Sem conexão. Tente novamente quando estiver online." Browsing and editing chores still work offline. NFR5 was amended and NFR5.1 added.

## Step 8: Project roadmap (2026-11-22)

**File:** [`specs/00-project/tasks.md`](../specs/00-project/tasks.md) · **Status:** Approved

| # | Stage |
|---|---|
| 01 | Firebase setup |
| 02 | Domain |
| 03 | Data and state |
| 04 | Onboarding |
| 05 | Today and Mine |
| 06 | Settings and chores |
| 07 | Scoreboard |
| 08 | Security and offline |
| 09 | Release check |

Each stage lists the requirement IDs it covers.

## Step 9: Stage 01 requirements, first draft (2026-11-22)

**File:** [`specs/01-firebase-setup/requirements.md`](../specs/01-firebase-setup/requirements.md) · **Status:** Draft

**Facts checked in the project:** Xcode 26.2; file-system-synchronized groups (new files are picked up automatically); Swift 5 mode with `MainActor` default isolation; tests already use Swift Testing; `.DS_Store` not ignored; git working tree has half-staged template moves.

**Sections drafted:** S01-R1 clean project, S01-R2 entry point, S01-R3 Firebase console setup, S01-R4 SDK, S01-R5 anonymous sign-in, S01-R6 build and tests, S01-R7 delivery.

**Open questions resolved**

| Question | Decision |
|---|---|
| Commit `GoogleService-Info.plist`? | No: keep it out of git and document how to download it (S01-R4.4, S01-R4.5) |
| Firestore location | `southamerica-east1`, São Paulo (S01-R3.4) |
| How to close each stage in git | A branch `stage/NN-name` plus a pull request per stage (S01-R7, added to `specs/README.md`) |

## Step 10: Stage 01 requirements, section-by-section review (2026-11-25)

The owner asked to review the stage 01 requirements **one section at a time**.

| Section | Result |
|---|---|
| S01-R1 Clean project | Added **S01-R1.5**: delete the template images (`Concert`, `Relax`, `Study`) and colors (`Ember`, `Ocean`, `Ruby`, `Sapphire`); keep only `AppIcon` and `AccentColor`. Member colors will use SwiftUI system colors. |
| S01-R2 App entry point | Approved, no changes. |
| S01-R3 Firebase project | Project named **`<your-project-id>`** (S01-R3.1); **Google Analytics off** (S01-R3.5). |
| S01-R4 Firebase SDK | Approved, no changes. |
| S01-R5 Anonymous sign-in | **S01-R5.5** changed: the error screen shows the cause after "Não foi possível conectar." (e.g. "Sem internet.", "Login anônimo desativado no Firebase.", "Muitas tentativas…", "Erro inesperado.") plus the "Tentar novamente" button. Added **S01-R5.7**: Debug builds also show the error code for unexpected errors. Approved. |
| S01-R6 Build and tests | Added **S01-R6.3**: a unit test checks that each sign-in failure cause maps to its message from the S01-R5.5 table. |
| S01-R7 Delivery | Approved, no changes. |

This journal was created during this review (after S01-R3), at the owner's request, to keep a detailed record of each step.

**Result:** all sections reviewed, no open questions. Stage 01 requirements **approved**.

## Step 11: Stage 01 design (2026-11-25)

**File:** [`specs/01-firebase-setup/design.md`](../specs/01-firebase-setup/design.md) · **Status:** Approved

The owner asked for the whole design at once instead of section by section.

**Found while designing:** the current `main` doesn't build. `AppView.swift` has a syntax error (`= false List`), and the template's `@main` lives in an untracked file. The cleanup removes both.

**Main points**
- **Order of work:** branch → clean → Firebase console + SDK → sign-in.
- **Cleanup:** delete `Example/`, `AppView.swift`, `Models/`, and the template images and colors; `git rm` the old paths so git matches the disk; ignore `.DS_Store` and `GoogleService-Info.plist`. No project-file change is needed for this, because the target uses a synchronized folder.
- **New files:** `App/HouseRemindersApp.swift`, `App/RootView.swift`, `Domain/SignInFailure.swift`, `Data/AuthService.swift` (+ Firebase and preview implementations), `State/SessionStore.swift`, `Views/ConnectedPlaceholderView.swift`, `HouseRemindersTests/SignInFailureTests.swift`.
- **Console steps** for the owner written out (also going into the repo README).
- **SDK:** Claude adds `firebase-ios-sdk` to `project.pbxproj` (Auth + Firestore only) and commits `Package.resolved`; Xcode's "Add Package Dependencies" is the fallback.
- **Startup:** `FirebaseApp.configure()` in `App.init`, with a clear `fatalError` if the plist is missing.
- **Sign-in:** `SessionStore` with phases `connecting` / `failed` / `signedIn`; reuses the saved user, otherwise signs in anonymously; retry goes back to `connecting`.
- **Error mapping:** `SignInFailure` is built from the error's domain and code (no Firebase import), mapping Firebase and network error codes to the four S01-R5.5 messages. Unknown errors show their code in Debug builds.
- **Verification:** a parameterized unit test for the mapping; manual checks for first launch, same uid after relaunch, no internet (Mac Wi-Fi off), and Anonymous disabled in the console.
- **Decisions S01-D1 to S01-D6** recorded in the design.

The owner approved the design as written.

## Step 12: Stage 01 tasks (2026-11-25)

**File:** [`specs/01-firebase-setup/tasks.md`](../specs/01-firebase-setup/tasks.md) · **Status:** Approved

15 tasks in 7 groups, each with an owner, the requirements it covers, and how it's verified:

| Group | Tasks | Owner |
|---|---|---|
| A. Branch | T1 create `stage/01-firebase-setup`, commit `specs/` and `documents/` | Claude |
| B. Cleanup | T2 template code, T3 template assets, T4 `.gitignore` | Claude |
| C. Entry point | T5 minimal `@main` + `RootView`, so `main` builds again before Firebase | Claude |
| D. Firebase console | T6 project, iOS app, Anonymous sign-in, Firestore, download the plist | **the owner** |
| E. SDK | T7 Firebase package, T8 configure at launch, T9 README setup section | Claude (T7 fallback: the owner in Xcode) |
| F. Sign-in | T10 `SignInFailure` + tests, T11 auth service, T12 `SessionStore`, T13 `RootView` states and placeholder | Claude |
| G. Verify and deliver | T14 manual checks on the simulator, T15 pull request + roadmap/journal update | Claude + the owner |

A coverage table maps every S01 criterion to its tasks.

The owner approved the tasks as written. The stage 01 spec is complete, and stage 01 moved to **In progress** in the roadmap.

## Step 13: Stage 01 implementation (2026-11-25)

Progress on [`specs/01-firebase-setup/tasks.md`](../specs/01-firebase-setup/tasks.md), one entry per task.

| Task | Result |
|---|---|
| T1 · Create the stage branch | Branch `stage/01-firebase-setup` created from `main`. First commit holds only `specs/` and `documents/`; the half-staged template changes were left out of it on purpose, for T2 to clean up. |
| T2 · Remove the template code | Before deleting, the prototype's 7 chore titles (only in the uncommitted `AppView.swift`) were saved in the project design §3, with suggested frequencies to confirm in stage 02. Then `Example/`, `AppView.swift` and `Models/` were deleted and every old template path removed from git. Checks passed: no `Moment` / `DataContainer` / `Hexagon` / `TemplateView` references, and `git status` shows only clean deletions. The app has no `@main` until T5, so it doesn't build in between. |
| T3 · Remove the template assets | Deleted `Assets.xcassets/Images/` (`Concert`, `Relax`, `Study`) and `Assets.xcassets/Colors/` (`Ember`, `Ocean`, `Ruby`, `Sapphire`). No remaining file referenced them. Check passed: the catalog holds only `AppIcon`, `AccentColor` and `Contents.json`. |
| T4 · Update `.gitignore` | Added `.DS_Store` and `GoogleService-Info.plist` (with a comment pointing to README › Setup). Checks passed: `git status` no longer lists any `.DS_Store`, none is tracked, and `git check-ignore` confirms the plist path is ignored before the file even exists. Group B (cleanup) is complete. |
| T5 · Add a minimal app entry point | Added `App/HouseRemindersApp.swift` (the only `@main`) and `App/RootView.swift`, which shows `ProgressView("Conectando…")` for now. **Spec change:** removing the template's example test would have deleted the `HouseRemindersTests` folder, which the test target needs, so that sub-step moved to T10, where `SignInFailureTests.swift` replaces it (logged in the tasks change log). Checks passed: `xcodebuild build` on the iPhone 17 simulator (iOS 26.2) succeeded with no errors or warnings, so the project builds again; `grep` finds exactly one `@main`. |
| T6 · Set up the Firebase project (the owner) | The owner created project `<your-project-id>` on the Spark plan with Analytics off, registered the iOS app `CA.HouseReminders`, enabled Anonymous sign-in, and created Firestore in `southamerica-east1` in production mode. **Spec change:** the Firebase console no longer has a "Build" menu; products are grouped by category. Design §4 now says Security → Authentication and Databases & storage → Firestore. Checks passed: `GoogleService-Info.plist` is in `HouseReminders/HouseReminders/` with `BUNDLE_ID` `CA.HouseReminders` and `PROJECT_ID` `<your-project-id>`, and `git check-ignore` confirms it is ignored. |
| T7 · Add the Firebase package | Claude added `firebase-ios-sdk` to `project.pbxproj`: minimum **13.2.0** (latest release), up to next major; `FirebaseAuth` and `FirebaseFirestore` linked to the app target only. **Hiccup:** the command-line resolve failed because Xcode was open and resolved the same packages at the same time (cache collisions), and `dl.google.com` downloads were slow (~180 KB/s) and timed out. Fix: let Xcode finish the resolve, then build reusing Xcode's package folder. Checks passed: `Package.resolved` pins Firebase 13.2.0 plus 12 dependencies (committed); the app builds with no errors and no warnings in our code; the test targets link no Firebase products; the app bundle contains Auth/Firestore and `GoogleService-Info.plist`, and no Analytics code (`FirebaseAnalytics` is resolved as part of the package graph but not linked). |
| T8 · Configure Firebase at launch | `HouseRemindersApp.init` checks that `GoogleService-Info.plist` is in the bundle (else `fatalError` pointing to README › Setup), then calls `FirebaseApp.configure()`. Checks passed: build with no errors or warnings in our code; exactly one `configure()` call; on the iPhone 17 simulator the app launches and keeps running with no Firebase configuration error or warning. The only Firebase log line is info-level `I-SWZ001014` (no App Delegate to attach to), expected for a SwiftUI app without push notifications. |
| T9 · Write the README setup section | Replaced the one-line `README.md` with: what the app is, requirements (Xcode 26.2, iOS 26.2, free Firebase project, 7-day expiry with a free Apple ID), **Setup** (Firebase project using the new sidebar paths, downloading `GoogleService-Info.plist` from Project settings and where to put it, opening and running), tests, and links to `specs/` and this journal. Check passed: the owner confirmed the setup steps match what was done in T6. Group E (SDK) is complete. |
| T10 · `SignInFailure` with tests | Added `Domain/SignInFailure.swift`: four cases (`noNetwork`, `anonymousDisabled`, `tooManyRequests`, `unexpected`), built from an error's domain and code without importing Firebase, with `message`, `fullMessage` and a Debug-only `debugCode`. It is `nonisolated` so the pure domain type isn't tied to the main actor (the app target defaults to `MainActor`). Added `HouseRemindersTests/SignInFailureTests.swift` and deleted the template's example test in the same commit. Checks passed: `xcodebuild test` succeeded, with 9 parameterized error cases, the `Error` initializer and the Debug-code rule all passing; the Firebase codes (17006, 17010, 17020, 17085) and the `FIRAuthErrorDomain` domain were confirmed against Firebase 13.2.0's source. |
| T10 follow-up · Error codes in their own file | At the owner's request, every error domain and code moved to `Domain/ErrorCodes.swift` as `code name: code value` dictionaries (`domains`, and `codes` grouped by domain: `firebaseAuth`, `url`). `SignInFailure` now maps errors with a `rules` table that refers to codes by name, and the tests read codes by name too, so each number is written exactly once. Because a misspelled name would silently return `nil`, a new test checks that every name in `rules` exists. Design §3 and §6 updated first (logged in its change log). Checks passed: `xcodebuild test` succeeded (7 known-error cases, unknown errors, name check, `Error` initializer, Debug-code rule); `grep` finds no error-code numbers outside `ErrorCodes.swift`. Known limit: since the tests read the numbers from `ErrorCodes` too, they no longer catch a wrong number there. |
| T11 · Auth service (2026-11-29) | Added `Data/AuthService.swift` (protocol), `Data/FirebaseAuthService.swift` and `Data/PreviewAuthService.swift` (Debug only; takes its errors by name from `ErrorCodes`). Checks: Debug and Release build with no errors and no warnings in our code; `FirebaseAuth` is imported only in `FirebaseAuthService.swift` (`HouseRemindersApp.swift` imports only `FirebaseCore`); Release contains no `PreviewAuthService`. **Hiccup:** the first Release build failed in the asset catalog step, with an `ibtoold` crash report; the rerun succeeded with no code change. Not exercised yet: nothing calls the service until T12, and real sign-in is checked in T14. |
| T12 · `SessionStore` (2026-11-29) | Added `State/SessionStore.swift` with `start()`, `retry()` and the three phases. **Design addition:** three rows in design §6, added while implementing: repeated calls are ignored, only one sign-in runs at a time, and a cancelled sign-in stays `connecting`. Checks: Debug tests and the Release build pass with no warnings in our code. Four temporary tests with a fake auth service passed (saved user, sign in once, fail then retry with overlapping calls, cancel then start again); they were deleted, since the stage's tasks don't include `SessionStore` tests. Not connected to the app until T13. |
| T12 follow-up · Cancelled sign-in message (2026-11-29) | At the owner's request, a cancelled sign-in is now shown to the member instead of staying in `connecting`: "Não foi possível conectar. O login foi cancelado." plus the retry button. Specs updated first (S01-R5.5, design §6). Added `SignInFailure.cancelled`, the `url.cancelled` code, and tests for both cancellation sources. Checks: tests pass, Release builds, no warnings in our code; a temporary test (deleted) confirmed that cancelling shows the failure and `retry()` works after it. **Known limit:** Firebase 13.2.0's `signInAnonymously()` doesn't react to Swift task cancellation (it wraps a completion handler), so cancelling our task lets the sign-in finish normally and this message will rarely appear in practice. |
| T13 · `RootView` states and placeholder screen (2026-11-29) | `RootView` switches on the session phase (connecting, failure with cause and "Tentar novamente", connected), `Views/ConnectedPlaceholderView.swift` added, `HouseRemindersApp` creates the `SessionStore`, and there is a `#Preview` per state. **Design addition (written first):** unit tests are hosted in the app, so test runs use a fake auth service and never sign in to the real Firebase project (design §6 "Test runs"). UI tests are not covered by that guard. Checks: Release builds, tests pass, no warnings in our code; a temporary test (removed) confirmed the guard; all seven states were screenshotted on the iPhone 17 simulator using the fake service (temporary launch switch, removed) and show the expected pt-BR text. The `#Preview` canvas itself was not opened, and the retry button was not tapped: T14 does that against real Firebase. |
| T13 follow-up · Warning icon (2026-11-29) | At the owner's request, a cancelled sign-in shows `exclamationmark.triangle`; every other failure keeps the Wi-Fi icon. Design §6 updated first. Checks: Release builds, tests pass, no warnings in our code, and simulator screenshots of the cancelled and no-internet screens show the right icons. |
| T14 · Manual checks (2026-11-29) | Run on a new dedicated simulator ("HouseReminders T14", iPhone 17, iOS 26.2) instead of erasing the owner's, with a build of commit `18409b0`. **First launch:** real anonymous sign-in reached "Conectado" with a uid. **Same uid:** identical across two relaunches. **Anonymous disabled:** after the owner turned it off, a fresh launch showed "Conectando…" and then "Não foi possível conectar. Login anônimo desativado no Firebase."; tapping "Tentar novamente" showed "Conectando…" and the same message again (video). **Retry:** after the owner turned it back on, tapping "Tentar novamente" showed "Conectando…" and then "Conectado" with a uid (video). **No internet:** with the Mac offline, a fresh launch showed "Não foi possível conectar. Sem internet." (no readable "Conectando…" frame in the video); after reconnecting, tapping "Tentar novamente" showed "Conectando…" and then "Conectado". **Final run:** unit tests pass, Debug and Release build, no warnings in our code; the plist is ignored and in no commit. UI tests were not run. Recordings were not kept, at the owner's request, and the offline helper script was deleted. **Users in the console:** the owner confirmed exactly three, one per successful sign-in (first launch, retry, reconnect), so relaunches, refused attempts and test runs created none. T14 is complete. |
| T16 · Move personal data to `.env` (2026-11-29, before T15) | The GitHub repository is public, so the owner asked for sensitive data in a git-ignored `.env`. An inventory found no API keys, tokens or plist secrets in any file or commit. Moved: member and pet names, Firebase project id, Apple team id (S01-R8, written first). `scripts/setup-env.sh` reads `.env` and generates the ignored `Local.xcconfig`; the docs now use neutral words. Owner's choices: keep all 21 existing commits and the current author email, so those values stay readable in history (the team id and name were already public on `main`). Checks: all targets get the team id from `.env`; tests pass; Debug and Release simulator builds also work without it; the script rejects a missing file, placeholders, a wrong project and shell code; `.env` is ignored and not in the app bundle; no `.env` value remains outside two exempt Xcode file headers. Not checked: signing for a real iPhone. |
| T15 · Open the pull request (2026-11-29) | Rechecked every S01 criterion, including a Debug build of a clean clone (without the plist and `.env`), then pushed the branch and opened [pull request 1](https://github.com/caiovini980/house-reminder/pull/1) with each criterion, how it was verified, and the known limits. The repository has no CI. The roadmap moves stage 01 to Done once the PR is merged. |

Pull request 1 was reviewed and merged by the owner on 2026-11-29. **Stage 01 is done.**

## Step 14: Stage 02 requirements (2026-11-29)

**File:** [`specs/02-domain/requirements.md`](../specs/02-domain/requirements.md) · **Status:** Approved

Written on branch `stage/02-domain`, started from `main` after the merge. Twelve sections: pure domain, types, frequency, title, due date, status, scoreboard, invite code, errors, suggested chores, tests and delivery.

| Question | Decision |
|---|---|
| Dog-walk suggestions | Say "o cachorro"; `DOG_NAME` is not read by anything |
| Suggested frequencies | Kept as guessed |
| Valid chore titles | 1 to 60 characters, trimmed, duplicates allowed (new R2.9) |
| House name | Fixed "Nossa casa"; renaming is for a later version (new R1.9) |

**Corrected in the project design while writing it:** date rules name the Gregorian calendar instead of the device's current one, and a scoreboard period excludes its end, because `DateInterval.contains` includes it and would count a Monday-midnight completion in two weeks. Both this and a third problem were confirmed by running them: adding one day to the start of a day without midnight (São Paulo, 2018-11-04) gives 01:00, so due dates are now always moved to the start of the day.

## Step 15: Stage 02 design (2026-11-29)

**File:** [`specs/02-domain/design.md`](../specs/02-domain/design.md) · **Status:** Approved

- **Shape:** value types and pure functions; titles, day counts and invite codes check themselves when created; time, calendar and randomness are always passed in.
- **Prototype first:** the date, title and code rules were tried in a throwaway program compiled with the app's concurrency settings. Due dates matched on every day from 2000 to 2035 in six time zones.
- **Found by the prototype:** a title made only of invisible characters would have been accepted (S02-R4.2 now rejects it), and counting across the day Samoa skipped in 2011 is wrong (accepted, S02-D5).
- **Tests:** one file per rule, and each important rule is broken on purpose once to prove a test catches it.
- **Project design aligned:** `InviteCode`, `DayCount` and `.partner(memberId)`.

## Step 16: Stage 02 tasks (2026-11-29)

**File:** [`specs/02-domain/tasks.md`](../specs/02-domain/tasks.md) · **Status:** Approved

Twelve tasks: foundations (T1–T5), rules (T6–T8), texts (T9–T10), then checks and pull request (T11–T12). Each code task commits a rule with its tests, and lists which rules are broken on purpose to prove that a test catches it. Pushing waits for the owner, because the repository is public.

## Step 17: Stage 02 implementation (2026-11-29)

The owner approved T1 to T11 in one go. The whole stage was written and passing first, then replayed one task at a time by a script: full unit tests, each listed rule broken on purpose (a test had to fail, not the build), the rule restored, one commit. "Breaks caught" counts those.

| Task | Result |
|---|---|
| T1 · Calendar and fixed test dates | Added `AppCalendar.swift`, `AppCalendarTests.swift`, `TestDates.swift`. 17 test runs pass, no warnings in our code. Breaks caught: 2 of 2. |
| T2 · Chore title | Added `ChoreTitle.swift`, `ChoreTitleTests.swift`. 36 test runs pass, no warnings in our code. Breaks caught: 5 of 5. |
| T3 · Frequency | Added `Frequency.swift`, `FrequencyTests.swift`. 47 test runs pass, no warnings in our code. Breaks caught: 5 of 5. |
| T4 · Invite code | Added `InviteCode.swift`, `InviteCodeTests.swift`. 66 test runs pass, no warnings in our code. Breaks caught: 3 of 3. |
| T5 · Models | Added `House.swift`, `Member.swift`, `Chore.swift`, `Completion.swift`, `ModelTests.swift`. 71 test runs pass, no warnings in our code. Breaks caught: 3 of 3. |
| T6 · Due date | Added `DueDateCalculator.swift`, `DueDateCalculatorTests.swift`. 83 test runs pass, no warnings in our code. Breaks caught: 4 of 4. |
| T7 · Chore status | Added `ChoreStatus.swift`, `ChoreStatusTests.swift`. 88 test runs pass, no warnings in our code. Breaks caught: 4 of 4. |
| T8 · Scoreboard | Added `Scoreboard.swift`, `ScoreboardTests.swift`. 100 test runs pass, no warnings in our code. Breaks caught: 6 of 6. |
| T9 · House errors | Added `HouseError.swift`, `HouseErrorTests.swift`. 101 test runs pass, no warnings in our code. Breaks caught: 1 of 1. |
| T10 · Suggested chores | Added `SuggestedChores.swift`, `SuggestedChoresTests.swift`. 104 test runs pass, no warnings in our code. Breaks caught: 3 of 3. |
| T11 · Whole-stage checks | Purity search: nothing in the code (one hit, a stage 01 comment that says not to import Firebase). Full suite: 104 of 104 with the default settings, and 104 of 104 in a temporary simulator set to Arabic (Saudi Arabia), Umm al-Qura calendar, week starting on Sunday and UTC+14 (Kiritimati). Debug, Release and clean-clone Debug builds succeed with no warnings in our code. |

**Notes**
- All 36 deliberate breaks were caught by a test.
- In the second run, a probe test in a throwaway copy confirmed that the unusual settings really took effect. The copy and the simulator were deleted.
- The clean clone was only built, not tested: without `GoogleService-Info.plist` the Firebase setup can't be exercised there.

**After T11: no blank titles at all**
- The owner required that a title never be empty, so the Braille blank gap was closed (S02-R4.2), spec first.
- Every assigned Unicode character (155,063) was drawn on the Mac to find the ones that leave no ink. Besides the Braille blank, that found U+FFF9–U+FFFC. The Egyptian hieroglyph blanks and the null notehead were added because Unicode defines them as blank. Two CJK letters that the Mac's fonts don't draw stay allowed.
- A blank symbol next to visible text is still fine.
- Tests written first: exactly the 8 new cases failed. With the fix, 126 of 126 test runs pass. 3 more breaks, all caught (39 in total). Release builds with no warnings in our code. The T11 counts above are from before this change; T12 repeated those checks.

**T12: recheck and pull request**
- All 38 criteria rechecked one by one against the code and tests, and the `.env` values searched in every commit of the branch: none found.
- 126 of 126 test runs with the default settings, and 126 of 126 under the unusual settings (confirmed again by a probe). Debug, Release and clean-clone Debug builds with no warnings in our code.
- A first clean-clone build was a false pass: the script had deleted its own folder, so the clone failed and the normal tree was built instead. Redone from a real clone.
- S02-R8.1 is done only as far as this stage goes: the generator takes a random source as input, and stage 03, which creates houses, must pass the system's secure one.
- The owner approved the push. Merging is the owner's step.

**Known limits**
- A character can still look blank on a phone whose fonts don't draw it.
- A due date could land on Samoa's skipped day, 30 December 2011 (S02-D5). Past dates only.
- The stage has no screens, so nothing was checked by running the app by hand. UI tests weren't run.

---

## Current status

- **Done:** stage 01 (Firebase setup), merged to `main`.
- **Specs approved:** stage 02 requirements, design and tasks.
- **In progress:** stage 02 implementation (Step 17): T1–T12 done; the pull request waits for the owner to review and merge it.
- **Code:** anonymous sign-in works; domain models and rules are written and tested; no product features on screen yet.
- **Git:** branch `stage/02-domain` pushed for its pull request.
