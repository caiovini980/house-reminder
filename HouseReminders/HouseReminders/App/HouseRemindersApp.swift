//
//  HouseRemindersApp.swift
//  HouseReminders
//

import FirebaseCore
import SwiftUI

/// App entry point. Configures Firebase before anything else touches it.
/// The session (anonymous sign-in) is connected in T13.
@main
struct HouseRemindersApp: App {
    init() {
        Self.configureFirebase()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }

    /// Configures Firebase exactly once, at launch (S01-R4.6).
    ///
    /// Without `GoogleService-Info.plist`, Firebase crashes with an unclear message,
    /// so we stop earlier with one that points to the setup steps (design S01-D5).
    private static func configureFirebase() {
        guard Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil else {
            fatalError("GoogleService-Info.plist is missing. See README › Setup.")
        }
        FirebaseApp.configure()
    }
}
