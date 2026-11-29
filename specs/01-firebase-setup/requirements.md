# Stage 01 Requirements: Firebase setup

**Status:** Approved · **Updated:** 2026-11-29 · **Refines:** NFR1, NFR3, R1.6 ([project requirements](../00-project/requirements.md))

## Goal

Leave the project clean and connected: the template code is gone, the folder layout from the design starts to exist, Firebase is installed and configured, and the app signs in anonymously on launch. No product features yet.

## Current state (2026-11-22)

- Xcode 26.2 project, iOS 26.2 target, bundle id `CA.HouseReminders`, Swift 5 mode with `MainActor` default isolation.
- The app target uses a file-system-synchronized group: files added on disk are picked up by Xcode without editing the project file.
- `HouseReminders/HouseReminders/` holds the template (`Example/`), the prototype `AppView.swift`, and an empty `Models/` folder. The git working tree has half-staged moves and deletions of those files.
- `.DS_Store` files are not ignored by git.
- Test target `HouseRemindersTests` already uses Swift Testing.

## Requirements

### S01-R1. Clean project

**Story:** As a developer, I want the template code removed, so the codebase only contains HouseReminders code.

- **S01-R1.1** The app target SHALL NOT contain the `Example/` folder, the prototype `AppView.swift`, or the empty `Models/` folder.
- **S01-R1.2** The project SHALL NOT reference `Moment`, `DataContainer`, or any hexagon/template type.
- **S01-R1.3** `.gitignore` SHALL ignore `.DS_Store` files, and no `.DS_Store` file SHALL be tracked.
- **S01-R1.4** The git working tree SHALL have no half-staged leftovers from the template: every template file is cleanly deleted.
- **S01-R1.5** The asset catalog SHALL NOT contain the template images (`Concert`, `Relax`, `Study`) or colors (`Ember`, `Ocean`, `Ruby`, `Sapphire`); only `AppIcon` and `AccentColor` remain.

### S01-R2. App entry point

- **S01-R2.1** The app SHALL have exactly one `@main` type, `HouseRemindersApp`, in `App/HouseRemindersApp.swift`.
- **S01-R2.2** The app SHALL show a `RootView` (in `App/RootView.swift`) as its only scene content.
- **S01-R2.3** Other design folders (`Domain/`, `Data/`, `State/`, `Views/`) SHALL be created by the stage that first puts a file in them, not as empty folders now.

### S01-R3. Firebase project (done by the owner in the Firebase console)

- **S01-R3.1** A Firebase project named `<your-project-id>` SHALL exist on the free Spark plan.
- **S01-R3.2** An iOS app SHALL be registered in that project with bundle id `CA.HouseReminders`.
- **S01-R3.3** The Anonymous sign-in provider SHALL be enabled in Firebase Authentication.
- **S01-R3.4** A Cloud Firestore database SHALL be created in **production mode** (all access denied), in location `southamerica-east1` (São Paulo). Stage 03 adds the rules it needs; final rules come in stage 08.
- **S01-R3.5** Google Analytics SHALL be turned off for the project.

### S01-R4. Firebase SDK

- **S01-R4.1** The project SHALL add `firebase-ios-sdk` through Swift Package Manager, pinned to "up to next major" from the latest release at the time of setup.
- **S01-R4.2** Only the `FirebaseAuth` and `FirebaseFirestore` products SHALL be linked to the app target.
- **S01-R4.3** `GoogleService-Info.plist` SHALL be included in the app target's bundle.
- **S01-R4.4** `GoogleService-Info.plist` SHALL be listed in `.gitignore` and never committed.
- **S01-R4.5** The repo `README.md` SHALL explain how to download `GoogleService-Info.plist` from the Firebase console and where to put it.
- **S01-R4.6** WHEN the app launches, it SHALL call `FirebaseApp.configure()` exactly once, before any other Firebase call.

### S01-R5. Anonymous sign-in

**Story:** As a member, I want the app to identify me without asking for an account (R1.6).

- **S01-R5.1** WHEN the app launches and there is no signed-in user, the app SHALL sign in anonymously.
- **S01-R5.2** WHEN the app launches and a user is already signed in, the app SHALL reuse that user and SHALL NOT create a new one.
- **S01-R5.3** The user id (uid) SHALL stay the same across app relaunches on the same device.
- **S01-R5.4** WHILE sign-in is in progress, `RootView` SHALL show a spinner with the text "Conectando…".
- **S01-R5.5** IF sign-in fails, THEN `RootView` SHALL show the message "Não foi possível conectar." followed by a description of the cause, and a "Tentar novamente" button that retries sign-in. The cause SHALL be one of:

  | Cause | Description shown |
  |---|---|
  | No network connection | "Sem internet." |
  | Anonymous sign-in disabled in the Firebase console | "Login anônimo desativado no Firebase." |
  | Too many attempts in a short time | "Muitas tentativas. Aguarde um pouco e tente de novo." |
  | Sign-in cancelled before it finished | "O login foi cancelado." |
  | Any other error | "Erro inesperado." |

  Example: "Não foi possível conectar. Sem internet."
- **S01-R5.6** WHEN sign-in succeeds, `RootView` SHALL show a temporary placeholder "Conectado" screen. In Debug builds it SHALL also show the uid, to verify S01-R5.3. This screen is replaced in stage 04.
- **S01-R5.7** IF the cause is "Erro inesperado.", THEN in Debug builds `RootView` SHALL also show the underlying error code, to help diagnose it.

### S01-R6. Build and tests

- **S01-R6.1** The app SHALL build for the iOS Simulator with no errors.
- **S01-R6.2** The `HouseRemindersTests` target SHALL build and its tests SHALL pass.
- **S01-R6.3** A unit test SHALL check that each sign-in failure cause maps to its description from the S01-R5.5 table.

### S01-R7. Delivery

- **S01-R7.1** The stage's work SHALL be done on branch `stage/01-firebase-setup` and delivered as a pull request to `main` on GitHub.
- **S01-R7.2** The pull request description SHALL list every acceptance criterion of this stage and how it was verified.

### S01-R8. Personal data stays out of git

The GitHub repository is public.

- **S01-R8.1** Personal and project-identifying values (member and pet names, Firebase project id, Apple team id) SHALL live in a `.env` file at the repo root, ignored by git and never committed.
- **S01-R8.2** A committed `.env.example` SHALL list every key with placeholder values.
- **S01-R8.3** Scripts and the Xcode build SHALL read these values from `.env` when they need them; the simulator build SHALL also work without it.
- **S01-R8.4** Specs, journal and README SHALL use neutral words instead of these values. Xcode file headers, git author data and existing git history are exempt.

## Out of scope

- Any Firestore read or write, and security rules.
- Domain types, repositories, and real screens.

## Open questions

None.

## Change log

- 2026-11-22: first version.
- 2026-11-22: resolved open questions: plist kept out of git (S01-R4.4, S01-R4.5), Firestore in `southamerica-east1` (S01-R3.4), branch + PR delivery (S01-R7).
- 2026-11-25: S01-R1 reviewed: added S01-R1.5 (remove template images and colors from the asset catalog).
- 2026-11-25: S01-R2 reviewed, no changes. S01-R3 reviewed: project named `<your-project-id>` (S01-R3.1), Google Analytics off (S01-R3.5).
- 2026-11-25: S01-R4 reviewed, no changes.
- 2026-11-25: S01-R5 reviewed: S01-R5.5 now shows the cause of the sign-in failure (table of causes and messages); added S01-R5.7 (error code in Debug for unexpected errors).
- 2026-11-25: S01-R5 approved.
- 2026-11-25: S01-R6 reviewed: added S01-R6.3 (unit test for the error-to-message mapping). S01-R7 reviewed, no changes. Stage 01 requirements approved.
- 2026-11-29: S01-R5.5 gained the "sign-in cancelled" cause and its message (the owner's request after T12).
- 2026-11-29: added S01-R8 (personal data in `.env`), because the repository is public.
