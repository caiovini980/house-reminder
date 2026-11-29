# HouseReminders

An iPhone app for a couple to share household chores: see what needs doing, claim a chore, mark it done, and keep a fair scoreboard of who did what. Data syncs between the two phones through Firebase.

The app's UI is in Portuguese (pt-BR); code and docs are in English.

## Requirements

- macOS with **Xcode 26.2** or later
- iOS **26.2** or later (simulator or iPhone)
- A Firebase project (free Spark plan) set up as described below
- A free Apple ID is enough to run on a device. Apps installed this way expire after 7 days; reinstall from Xcode to renew.

## Setup

The Firebase config file `GoogleService-Info.plist` is **not in git**. Each developer downloads it from the Firebase console.

### 1. Firebase project (once)

If the `<your-project-id>` project already exists, skip to step 2.

In the [Firebase console](https://console.firebase.google.com):

1. **Create a project** named `<your-project-id>`. Turn **off** Google Analytics.
2. **Add app → iOS** with bundle id `CA.HouseReminders`. Skip the wizard's SDK and code steps; the project already does them.
3. In the left sidebar, **Security → Authentication → Get started → Sign-in method → Anonymous → Enable → Save**.
4. In the left sidebar, **Databases & storage → Firestore → Create database**:
   - Location: `southamerica-east1 (São Paulo)`. This can't be changed later.
   - Choose **Start in production mode**.

The console's sidebar groups products by category, and these names may move. If you can't find a product, type its name in the console's product search.

### 2. Get `GoogleService-Info.plist`

1. In the Firebase console, open **Project settings** (gear icon) → **General** → **Your apps** → the iOS app `CA.HouseReminders`.
2. Download **`GoogleService-Info.plist`**.
3. Put it in `HouseReminders/HouseReminders/`, next to the `App/` folder:

   ```
   HouseReminders/
     HouseReminders/
       App/
       GoogleService-Info.plist   ← here
   ```

Xcode picks it up automatically; there's no need to add it to the project by hand. `.gitignore` keeps it out of git.

If the file is missing, the app stops at launch with "GoogleService-Info.plist is missing. See README › Setup."

### 3. Create `.env`

Personal values stay out of git, in a `.env` file at the repo root:

1. Copy the template, then fill in your values:

   ```bash
   cp .env.example .env
   ```

2. Generate the Xcode configuration. Run this again whenever you change `.env`:

   ```bash
   scripts/setup-env.sh
   ```

Set your team in `.env`, not in Xcode's Signing & Capabilities tab, which would write it back into the project file. The simulator works without this step; running on an iPhone needs it.

### 4. Open and run

1. Open `HouseReminders/HouseReminders.xcodeproj` in Xcode.
2. Wait for Xcode to resolve the Swift packages (Firebase). The first time this can take several minutes. Versions are pinned in `Package.resolved`.
3. Choose an iPhone simulator and press **Run** (⌘R).

## Tests

In Xcode, **Product → Test** (⌘U), or from the terminal:

```bash
xcodebuild test -project HouseReminders/HouseReminders.xcodeproj -scheme HouseReminders -destination 'platform=iOS Simulator,name=iPhone 17'
```

## How this project is built

- [`specs/`](specs/): the project follows Spec Driven Development. Every stage has approved requirements, a design and a task list before any code is written. Start with [`specs/README.md`](specs/README.md) and the [roadmap](specs/00-project/tasks.md).
- [`documents/project-journal.md`](documents/project-journal.md): a running record of every step and decision.
