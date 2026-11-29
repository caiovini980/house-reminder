# Stage 01 Tasks: Firebase setup

**Status:** Approved · **Updated:** 2026-11-25 · **Implements:** [design.md](design.md)

Tasks run in order. Each one names who does it, the requirements it covers, and how it's verified. Check a task off `[x]` only after its verification passes. Each task (or small group) is one commit on `stage/01-firebase-setup`.

**Done by:** **Claude** = in code by Claude · **the owner** = by the project owner (Firebase console or Xcode UI)

## A. Branch

- [x] **T1 · Create the stage branch** · Claude · S01-R7.1
  - Create `stage/01-firebase-setup` from `main`.
  - First commit: `specs/` and `documents/` as they are now.
  - *Verify:* `git branch --show-current` is `stage/01-firebase-setup`; `git log -1 --stat` lists only `specs/` and `documents/` files.

## B. Cleanup

- [x] **T2 · Remove the template code** · Claude · S01-R1.1, S01-R1.2, S01-R1.4
  - Delete `Example/`, `AppView.swift`, and `Models/` from disk.
  - `git rm` every old template path still in the index (`CustomViews/`, `Logic/`, `Tabs/`, `Models/Moment.swift`, `HouseRemindersApp.swift`, `Example/…`).
  - *Verify:* `grep -rE "Moment|DataContainer|Hexagon|TemplateView" HouseReminders/` finds nothing; `git status` shows only clean deletions (no `AM`, `RM`, or `??` template entries).

- [x] **T3 · Remove the template assets** · Claude · S01-R1.5
  - Delete `Assets.xcassets/Images/` and `Assets.xcassets/Colors/`.
  - *Verify:* `Assets.xcassets` holds only `AppIcon.appiconset`, `AccentColor.colorset`, and `Contents.json`.

- [x] **T4 · Update `.gitignore`** · Claude · S01-R1.3, S01-R4.4
  - Add `.DS_Store` and `GoogleService-Info.plist`.
  - *Verify:* `git status` no longer lists `.DS_Store` files; `git ls-files | grep DS_Store` is empty.

## C. Entry point

- [x] **T5 · Add a minimal app entry point** · Claude · S01-R2.1, S01-R2.2, S01-R6.1
  - `App/HouseRemindersApp.swift` with `@main`, and `App/RootView.swift` showing a static `Text("Conectando…")` for now.
  - *Verify:* `xcodebuild build` for an iPhone simulator succeeds, so `main` is buildable again before Firebase comes in. Exactly one `@main` in the target (`grep -r "@main"`).

## D. Firebase console

- [x] **T6 · Set up the Firebase project** · **the owner** · S01-R3.1–S01-R3.5
  - Follow [design §4](design.md#4-firebase-console-setup-s01-r3-done-by-the-owner): project `<your-project-id>`, Analytics off, iOS app `CA.HouseReminders`, Anonymous sign-in on, Firestore in `southamerica-east1` in production mode.
  - Put `GoogleService-Info.plist` in `HouseReminders/HouseReminders/`.
  - *Verify (the owner):* the console shows the iOS app, Anonymous as "Enabled", and the Firestore database in `southamerica-east1`. *Verify (Claude):* the plist exists, its `BUNDLE_ID` is `CA.HouseReminders`, and `git check-ignore` reports it as ignored.

## E. SDK

- [x] **T7 · Add the Firebase package** · Claude (fallback: the owner in Xcode) · S01-R4.1, S01-R4.2
  - Edit `project.pbxproj` as in [design §5](design.md#5-sdk-integration-s01-r4): package reference with "Up to Next Major" from the latest release, `FirebaseAuth` and `FirebaseFirestore` on the app target only.
  - Run `xcodebuild -resolvePackageDependencies`; commit `Package.resolved`.
  - *Verify:* resolution succeeds; Xcode opens the project without errors; the test targets link no Firebase product.

- [x] **T8 · Configure Firebase at launch** · Claude · S01-R4.3, S01-R4.6
  - In `HouseRemindersApp.init`: missing-plist guard with `fatalError`, then `FirebaseApp.configure()`.
  - *Verify:* the app builds and launches on the simulator without a Firebase configuration warning in the console log; `FirebaseApp.configure()` appears once in the codebase.

- [x] **T9 · Write the README setup section** · Claude · S01-R4.5
  - Repo `README.md`: what the app is, requirements (Xcode 26.2, iOS 26.2), and "Setup" with the console steps and where to put the plist.
  - *Verify:* the owner reads it and confirms the steps match what was done in T6.

## F. Sign-in

- [x] **T10 · `SignInFailure` with tests** · Claude · S01-R5.5, S01-R5.7, S01-R6.3
  - `Domain/SignInFailure.swift`: cases, error-code constants, `message`, `fullMessage`, `debugCode`.
  - `HouseRemindersTests/SignInFailureTests.swift`: parameterized test for every row of the design table, plus an unknown error.
  - Delete the template's `HouseRemindersTests.swift` (empty `example()` test) in the same commit, so the test folder is never empty.
  - *Verify:* `xcodebuild test` passes.

- [x] **T11 · Auth service** · Claude · S01-R5.1, S01-R5.2, S01-R5.3
  - `Data/AuthService.swift` (protocol), `Data/FirebaseAuthService.swift`, `Data/PreviewAuthService.swift`.
  - *Verify:* builds; `FirebaseAuth` is imported only in `FirebaseAuthService.swift` and `HouseRemindersApp.swift`.

- [x] **T12 · `SessionStore`** · Claude · S01-R5.1, S01-R5.2, S01-R5.5
  - `State/SessionStore.swift` with `start()` and `retry()` as in the design's behavior table.
  - *Verify:* builds; previews in T13 exercise each phase.

- [x] **T13 · `RootView` states and placeholder screen** · Claude · S01-R5.4–S01-R5.7
  - `RootView` switches on `phase`; failure view with message, retry button and Debug code; `Views/ConnectedPlaceholderView.swift` with "Conectado" and Debug uid.
  - `#Preview`s for connecting, signed in, and each failure cause.
  - *Verify:* every preview renders with the expected pt-BR text.

## G. Verification and delivery

- [x] **T14 · Manual checks on the simulator** · Claude + the owner · S01-R5.1–S01-R5.6, S01-R6.1, S01-R6.2
  - Run every check in [design §8](design.md#8-manual-verification): first launch, same uid after relaunch, no internet (Mac Wi-Fi off), Anonymous disabled in the console (the owner toggles it).
  - Run `xcodebuild test` one last time.
  - *Verify:* each check's expected result is observed; record the outcome for the PR.

- [x] **T16 · Move personal data to `.env`** (runs before T15) · Claude · S01-R8.1–S01-R8.4
  - `.env`, `.env.example`, ignore rules, `scripts/setup-env.sh`, `Base.xcconfig`; neutral wording in the docs.
  - *Verify:* git ignores `.env` and `Local.xcconfig`; the build gets the team id from `.env` and the simulator build works without it; no `.env` value remains in the docs.

- [ ] **T15 · Open the pull request** · Claude · S01-R7.1, S01-R7.2
  - Push the branch; open a PR to `main` titled "Stage 01: Firebase setup" with a checklist of every S01 criterion and how it was verified.
  - Update the roadmap (`00-project/tasks.md`, stage 01 → `Done` once merged) and the project journal.
  - *Verify:* the PR is open on GitHub and its checklist covers S01-R1.1 to S01-R8.4.

## Coverage

| Requirement | Tasks |
|---|---|
| S01-R1.1–R1.5 | T2, T3, T4 |
| S01-R2.1–R2.3 | T5 (folders created by T10–T13) |
| S01-R3.1–R3.5 | T6 |
| S01-R4.1–R4.6 | T4, T7, T8, T9 |
| S01-R5.1–R5.7 | T10–T14 |
| S01-R6.1–R6.3 | T5, T10, T14 |
| S01-R7.1–R7.2 | T1, T15 |
| S01-R8.1–R8.4 | T16 |

## Change log

- 2026-11-25: first version.
- 2026-11-25: tasks approved; implementation started.
- 2026-11-25: moved "remove the template's example test" from T5 to T10: deleting the only test file removes the `HouseRemindersTests` folder, which the test target needs.
- 2026-11-29: added T16, before T15.
