//
//  SessionStore.swift
//  HouseReminders
//

import Observation

/// Who is using the app on this device, and how far sign-in has got.
@Observable
final class SessionStore {
    enum Phase: Equatable {
        case connecting
        case failed(SignInFailure)
        case signedIn(uid: String)
    }

    private(set) var phase: Phase = .connecting

    @ObservationIgnored private let auth: any AuthService
    @ObservationIgnored private var isSigningIn = false

    init(auth: any AuthService) {
        self.auth = auth
    }

    /// Reuses the user saved on this device, or signs in anonymously (S01-R5.1, S01-R5.2).
    /// Does nothing once sign-in has finished, so the view can safely call it again.
    func start() async {
        guard phase == .connecting else { return }
        await connect()
    }

    /// Tries again after a failure (S01-R5.5). Does nothing in any other phase.
    func retry() async {
        guard case .failed = phase else { return }
        phase = .connecting
        await connect()
    }

    /// Runs one sign-in at a time: a second one could create a second anonymous user.
    private func connect() async {
        guard !isSigningIn else { return }
        isSigningIn = true
        defer { isSigningIn = false }

        if let uid = auth.currentUserId {
            phase = .signedIn(uid: uid)
            return
        }

        do {
            phase = .signedIn(uid: try await auth.signInAnonymously())
        } catch is CancellationError {
            // The view went away mid sign-in. Stay in `.connecting` so `start()` can run again.
        } catch {
            phase = .failed(SignInFailure(error: error))
        }
    }
}
