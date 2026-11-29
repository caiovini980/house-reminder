//
//  AuthService.swift
//  HouseReminders
//

/// Identifies the member without an account (R1.6).
///
/// Hides Firebase from the rest of the app: `FirebaseAuthService` is used by the app,
/// `PreviewAuthService` by `#Preview`s.
protocol AuthService {
    /// The user already signed in on this device, if any (S01-R5.2, S01-R5.3).
    var currentUserId: String? { get }

    /// Signs in anonymously and returns the new user's id (S01-R5.1).
    /// Throws the underlying error; `SignInFailure(error:)` turns it into a message.
    func signInAnonymously() async throws -> String
}
