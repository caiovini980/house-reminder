//
//  FirebaseAuthService.swift
//  HouseReminders
//

import FirebaseAuth

/// `AuthService` backed by Firebase Auth.
///
/// Firebase keeps the signed-in user in the keychain, so the same user id comes back
/// on every launch (S01-R5.2, S01-R5.3). Create it only after `FirebaseApp.configure()`.
struct FirebaseAuthService: AuthService {
    var currentUserId: String? {
        Auth.auth().currentUser?.uid
    }

    func signInAnonymously() async throws -> String {
        try await Auth.auth().signInAnonymously().user.uid
    }
}
