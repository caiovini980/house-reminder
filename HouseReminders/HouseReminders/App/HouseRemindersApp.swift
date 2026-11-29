//
//  HouseRemindersApp.swift
//  HouseReminders
//

import FirebaseCore
import SwiftUI

/// App entry point. Configures Firebase before anything else touches it.
@main
struct HouseRemindersApp: App {
    @State private var session: SessionStore

    init() {
        Self.configureFirebase()
        _session = State(initialValue: SessionStore(auth: Self.makeAuthService()))
    }

    var body: some Scene {
        WindowGroup {
            RootView(session: session)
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

    /// Unit tests are hosted in the app, so they get a fake that never signs in.
    /// Otherwise each run could leave an anonymous user in the real Firebase project.
    private static func makeAuthService() -> any AuthService {
        #if DEBUG
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return PreviewAuthService(behavior: .hangs)
        }
        #endif
        return FirebaseAuthService()
    }
}
