# Stage 01 Design: Firebase setup

**Status:** Approved · **Updated:** 2026-11-29 · **Implements:** [requirements.md](requirements.md) · **Follows:** [project design](../00-project/design.md)

## 1. Overview

Stage 01 does four things, in this order:

1. **Branch:** start `stage/01-firebase-setup` from `main`.
2. **Clean:** remove the template and fix the git working tree.
3. **Connect:** the owner sets up the Firebase console; the SDK is added and configured.
4. **Sign in:** a small session layer signs in anonymously and `RootView` shows its state.

```
HouseRemindersApp ──init──► FirebaseApp.configure()
        │
        └─► RootView ──.task──► SessionStore.start()
                │                    │
                │                    ▼
                │              AuthService (protocol)
                │               ├─ FirebaseAuthService   (app)
                │               └─ PreviewAuthService    (#Preview only)
                ▼
     phase: .connecting │ .failed(SignInFailure) │ .signedIn(uid)
```

## 2. Project cleanup (S01-R1)

**Found during design:** the current `main` does not build. `AppView.swift` has a syntax error (`@State var showGetterPopup: Bool = false List`), and the template's `@main` is in an untracked file. Cleanup fixes both by removing them.

| Item | Action |
|---|---|
| `Example/` (tracked and untracked files) | Delete from disk and `git rm -r` |
| Old paths still in git (`CustomViews/`, `Logic/`, `Tabs/`, `Models/Moment.swift`, `HouseRemindersApp.swift`) | `git rm` so the index matches the disk (S01-R1.4) |
| `AppView.swift` | Delete; its suggested chore titles are kept for stage 02 in the project design (§3) |
| `Models/` (empty) | Delete |
| `Assets.xcassets/Images/`, `Assets.xcassets/Colors/` | Delete both folders (S01-R1.5) |
| `.gitignore` | Add `.DS_Store` and `GoogleService-Info.plist` (S01-R1.3, S01-R4.4) |

**Check for S01-R1.2:** `grep -rE "Moment|DataContainer|Hexagon|TemplateView" HouseReminders/` returns nothing.

Because the app target is a file-system-synchronized group, deleting files on disk is enough for Xcode. `project.pbxproj` needs no change for the cleanup.

## 3. Files after this stage

```
HouseReminders/HouseReminders/
  App/
    HouseRemindersApp.swift       @main, configures Firebase, owns SessionStore
    RootView.swift                switches on SessionStore.phase
  Domain/
    ErrorCodes.swift              error domains and codes, as name → value dictionaries
    SignInFailure.swift           failure causes + pt-BR messages (pure Swift)
  Data/
    AuthService.swift             protocol AuthService
    FirebaseAuthService.swift     Firebase implementation
    PreviewAuthService.swift      fake for #Preview
  State/
    SessionStore.swift            @Observable phase machine
  Views/
    ConnectedPlaceholderView.swift   temporary "Conectado" screen (replaced in stage 04)
  Assets.xcassets/                AppIcon, AccentColor only
  GoogleService-Info.plist        not in git
HouseRemindersTests/
  SignInFailureTests.swift
```

Each folder is created by this stage because this stage puts a file in it, which fits S01-R2.3.

## 4. Firebase console setup (S01-R3, done by the owner)

1. [console.firebase.google.com](https://console.firebase.google.com) → **Create a project** → name `<your-project-id>` → **turn off Google Analytics** → Create. The new project is on the free Spark plan.
2. **Add app → iOS**: bundle id `CA.HouseReminders`, nickname "HouseReminders". Download `GoogleService-Info.plist`. Skip the SDK and initialization steps of the wizard, because the code does those.
3. **Security (Segurança) → Authentication → Get started → Sign-in method → Anonymous → Enable**.
4. **Databases & storage (Bancos de dados e armazenamento) → Firestore → Create database** → location `southamerica-east1 (São Paulo)` → **Start in production mode**.
5. Put `GoogleService-Info.plist` in `HouseReminders/HouseReminders/`, next to the `App/` folder.

The same steps go in the repo `README.md` under "Setup" (S01-R4.5).

The console no longer has a "Build" menu: products are grouped by category in the left sidebar under "Product categories". If a menu moves again, the console's product search finds "Authentication" and "Firestore" directly.

## 5. SDK integration (S01-R4)

**Package:** `https://github.com/firebase/firebase-ios-sdk`, rule "Up to Next Major Version" from the latest release on the day of setup. Products linked to the `HouseReminders` target: `FirebaseAuth`, `FirebaseFirestore`. Nothing is linked to the test targets.

**How it's added:** Claude edits `project.pbxproj` and adds:

- an `XCRemoteSwiftPackageReference` on the project,
- two `XCSwiftPackageProductDependency` entries in the app target's `packageProductDependencies`,
- two `PBXBuildFile` entries in the app's Frameworks build phase.

Then `xcodebuild -resolvePackageDependencies` creates `Package.resolved`, which is committed so both machines get the same versions. If the edit can't be resolved cleanly, the fallback is the owner adding the package in Xcode (**File → Add Package Dependencies…**) with the same rule and products.

**Plist in the bundle (S01-R4.3):** the synchronized group adds any file in `HouseReminders/HouseReminders/` to the app's resources automatically, so dropping the plist there is enough.

**Configure once (S01-R4.6):**

```swift
@main
struct HouseRemindersApp: App {
    @State private var session: SessionStore

    init() {
        FirebaseApp.configure()   // first and only Firebase call before anything else
        _session = State(initialValue: SessionStore(auth: FirebaseAuthService()))
    }

    var body: some Scene {
        WindowGroup { RootView(session: session) }
    }
}
```

`SessionStore` and `FirebaseAuthService` are created after `configure()`, inside `init`, so no Firebase API is touched earlier.

**Missing plist guard:** without the plist, `FirebaseApp.configure()` crashes with an unclear message. Before calling it, `init` checks `Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist")`. If it's missing, the app stops with `fatalError("GoogleService-Info.plist is missing. See README › Setup.")`. This only affects a developer who skipped the setup.

## 6. Sign-in (S01-R5)

### AuthService

```swift
protocol AuthService {
    var currentUserId: String? { get }          // persisted user, if any
    func signInAnonymously() async throws -> String   // returns the uid
}
```

`FirebaseAuthService` wraps `Auth.auth().currentUser?.uid` and `Auth.auth().signInAnonymously()`. Firebase stores the session in the keychain, which gives S01-R5.2 and S01-R5.3 without extra code.

### SessionStore

```swift
@Observable final class SessionStore {
    enum Phase: Equatable { case connecting, failed(SignInFailure), signedIn(uid: String) }
    private(set) var phase: Phase = .connecting

    func start() async            // reuse currentUserId, or sign in
    func retry() async            // phase = .connecting, then sign in again
}
```

| Situation | Behavior | Req. |
|---|---|---|
| `currentUserId != nil` at start | `.signedIn(uid)` immediately, no network call | S01-R5.2, S01-R5.3 |
| `currentUserId == nil` | `.connecting` → `signInAnonymously()` → `.signedIn(uid)` | S01-R5.1, S01-R5.4 |
| Sign-in throws | `.failed(SignInFailure(error))` | S01-R5.5 |
| Retry tapped | back to `.connecting`, sign in again; the button is not shown while connecting, so double taps can't start two sign-ins | S01-R5.5 |
| `start()` called again after it finished, or `retry()` outside `.failed` | ignored | S01-R5.2 |
| A call while sign-in is already running | ignored, so two anonymous users can't be created | S01-R5.2 |
| Sign-in cancelled (e.g. the view went away) | `.failed(.cancelled)`: shows the message and the retry button; `start()` doesn't restart it on its own | S01-R5.5 |

`RootView` calls `start()` from `.task`, so it runs once when the view appears. In stage 03/04, `HouseStore` takes the uid from `SessionStore` and adds the onboarding/ready phases described in the project design.

### SignInFailure (Domain)

Pure Swift, built from an error's `domain` and `code`, so it can be tested without Firebase (S01-R6.3).

| Case | Matches | `message` |
|---|---|---|
| `.noNetwork` | `FIRAuthErrorDomain` 17020 (`networkError`), or `NSURLErrorDomain` -1009 / -1020 / -1001 (no connection, data not allowed, timed out) | "Sem internet." |
| `.anonymousDisabled` | `FIRAuthErrorDomain` 17006 (`operationNotAllowed`) or 17085 (`adminRestrictedOperation`) | "Login anônimo desativado no Firebase." |
| `.tooManyRequests` | `FIRAuthErrorDomain` 17010 (`tooManyRequests`) | "Muitas tentativas. Aguarde um pouco e tente de novo." |
| `.cancelled` | Swift's `CancellationError` (matched by type), or `NSURLErrorDomain` -999 (cancelled) | "O login foi cancelado." |
| `.unexpected(domain:code:)` | anything else | "Erro inesperado." |

- `fullMessage` = `"Não foi possível conectar. " + message`, for example "Não foi possível conectar. Sem internet."
- `debugCode` = `"\(domain) \(code)"`, only for `.unexpected` (S01-R5.7).
- The error domains and codes live in their own file, `Domain/ErrorCodes.swift`, as dictionaries of `code name: code value` (one per domain: `firebaseAuth`, `url`, plus a `domains` dictionary). Every place that needs a code, in `SignInFailure` and in the tests, reads it from there by name, so each number is written exactly once. A comment points to Firebase's `AuthErrorCode`, and the domain layer still doesn't import Firebase.
- Because a dictionary lookup by a misspelled name returns `nil` instead of failing to compile, a unit test checks that every name `SignInFailure` uses exists in `ErrorCodes`.

### Test runs

Unit tests are hosted in the app, so launching it for tests would sign in for real and leave an anonymous user in Firebase on every fresh simulator. In Debug builds, when the `XCTestConfigurationFilePath` environment variable is set (a unit test run), `HouseRemindersApp` gives `SessionStore` a `PreviewAuthService` that never finishes. UI tests launch the app as a separate process, so this doesn't cover them.

### RootView

| Phase | Shows |
|---|---|
| `.connecting` | `ProgressView("Conectando…")` (S01-R5.4) |
| `.failed(f)` | `ContentUnavailableView` with a `wifi.exclamationmark` icon (`exclamationmark.triangle` for `.cancelled`), `f.fullMessage`, and a `"Tentar novamente"` button that calls `retry()`. `#if DEBUG`: when the failure is `.unexpected`, a caption with `f.debugCode` (S01-R5.5, S01-R5.7) |
| `.signedIn(uid)` | `ConnectedPlaceholderView`: a checkmark icon and "Conectado". `#if DEBUG`: the uid in a monospaced, selectable caption (S01-R5.6) |

`#Preview`s use `PreviewAuthService` for each state: connecting (never returns), signed in, and each failure cause.

## 7. Tests (S01-R6)

- **`SignInFailureTests`** (Swift Testing), one parameterized test over `(domain, code, expected case, expected fullMessage)` covering every row of the table above, plus an unknown error that becomes `.unexpected` with the right `debugCode` (S01-R6.3).
- The template's empty `example()` test is removed; the UI test targets stay as generated.
- **Build check:** `xcodebuild build` and `xcodebuild test` on an iPhone simulator (S01-R6.1, S01-R6.2).

## 8. Manual verification

| Check | How | Req. |
|---|---|---|
| First launch signs in | Fresh simulator → see "Conectando…" then "Conectado" + uid; the user appears under Authentication → Users in the console | S01-R5.1, S01-R5.4, S01-R5.6 |
| Same uid after relaunch | Quit and relaunch → same uid shown, no new user in the console | S01-R5.2, S01-R5.3 |
| No internet | Erase the simulator, turn off the Mac's Wi-Fi, launch → "Não foi possível conectar. Sem internet."; turn Wi-Fi on, tap "Tentar novamente" → "Conectado" | S01-R5.5 |
| Anonymous disabled | Turn off the Anonymous provider in the console, erase the simulator, launch → "…Login anônimo desativado no Firebase."; turn it back on | S01-R5.5 |
| Plist not in git | `git status` / `git check-ignore` shows the plist as ignored | S01-R4.4 |

## 9. Git and delivery (S01-R7)

- Branch `stage/01-firebase-setup` from `main`. The first commit includes `specs/` and `documents/`.
- Commits follow the task list (one per task or small group of tasks).
- PR to `main` with a checklist of every S01 criterion and how it was verified (§7, §8).

## Local configuration (S01-R8)

| Piece | In git? | Role |
|---|---|---|
| `.env` | No | `OWNER_NAME`, `DOG_NAME`, `FIREBASE_PROJECT_ID`, `APPLE_TEAM_ID` |
| `.env.example` | Yes | The same keys with placeholders |
| `scripts/setup-env.sh` | Yes | Reads `.env` (as text, never executed), checks that `GoogleService-Info.plist` belongs to `FIREBASE_PROJECT_ID`, and writes `Local.xcconfig` |
| `HouseReminders/Config/Local.xcconfig` | No | Generated: `DEVELOPMENT_TEAM` |
| `HouseReminders/Config/Base.xcconfig` | Yes | Base configuration of the project; optionally includes `Local.xcconfig` |

An iPhone app can't read `.env` at run time, and anything it shows ships inside the app. So `.env` keeps values out of git; it doesn't hide them from someone who has the app. The suggested chores say "o cachorro" (stage 02 spec), so nothing reads `DOG_NAME`.

## 10. Decisions

| # | Decision | Why |
|---|---|---|
| S01-D1 | `FirebaseApp.configure()` in `App.init`, not an `AppDelegate` | Simplest for SwiftUI; Auth and Firestore don't need app delegate callbacks (no push in v1) |
| S01-D2 | A separate `SessionStore` now, used by `HouseStore` later | Keeps sign-in testable and small; avoids building `HouseStore` before stage 03 |
| S01-D3 | `SignInFailure` built from `domain` + `code` | Lets the domain and its tests stay free of Firebase |
| S01-D4 | Claude edits `project.pbxproj` to add the package, with Xcode as fallback | Keeps the setup reproducible from the branch; Xcode UI is the safety net |
| S01-D5 | `fatalError` when the plist is missing | Turns an obscure Firebase crash into a clear setup message |
| S01-D6 | Commit `Package.resolved` | Same Firebase version on every machine and in the PR |

## Open questions

None.

## Change log

- 2026-11-25: first version.
- 2026-11-25: design approved.
- 2026-11-25: §4 console paths updated to the new sidebar (Security → Authentication, Databases & storage → Firestore); there is no "Build" menu anymore.
- 2026-11-25: error codes moved to `Domain/ErrorCodes.swift` as name → value dictionaries, referenced everywhere they're used, with a test that every name used exists (the owner's request after T10).
- 2026-11-29: §6 `SessionStore` table gained the repeated-call, concurrent-call and cancellation rows (stage 01, T12).
- 2026-11-29: a cancelled sign-in is now shown to the member as `.cancelled`, replacing the earlier "stays `.connecting`" row (§6).
- 2026-11-29: §6 "Test runs" added: unit test runs never sign in to the real Firebase project (stage 01, T13).
- 2026-11-29: §6 `RootView`: a cancelled sign-in shows a warning icon instead of the Wi-Fi one (the owner's request after T13).
- 2026-11-29: added "Local configuration" (S01-R8).
- 2026-11-29: suggested chores don't use `DOG_NAME` (decided in the stage 02 spec).
