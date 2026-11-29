//
//  PreviewAuthService.swift
//  HouseReminders
//

import Foundation

#if DEBUG
/// Fake `AuthService` for `#Preview`s. Never touches Firebase or the network.
struct PreviewAuthService: AuthService {
    enum Behavior {
        /// A user is already signed in.
        case alreadySignedIn(uid: String)
        /// Nobody is signed in; signing in works.
        case signsIn(uid: String)
        /// Nobody is signed in; signing in never finishes.
        case hangs
        /// Nobody is signed in; signing in fails with the named error from `ErrorCodes`.
        case fails(domainName: String, codeName: String)
        /// Nobody is signed in; signing in fails with an error the app doesn't recognize.
        case failsUnexpectedly
    }

    let behavior: Behavior

    var currentUserId: String? {
        if case let .alreadySignedIn(uid) = behavior { return uid }
        return nil
    }

    func signInAnonymously() async throws -> String {
        switch behavior {
        case let .alreadySignedIn(uid), let .signsIn(uid):
            return uid
        case .hangs:
            try await Task.sleep(for: .seconds(3600))
            throw CancellationError()
        case let .fails(domainName, codeName):
            throw Self.error(domainName: domainName, codeName: codeName)
        case .failsUnexpectedly:
            throw NSError(domain: "PreviewErrorDomain", code: 42)
        }
    }

    /// Builds the named error. A name missing from `ErrorCodes` is a mistake in the preview,
    /// so it stops there instead of silently showing the wrong message.
    private static func error(domainName: String, codeName: String) -> NSError {
        guard let domain = ErrorCodes.domains[domainName],
              let code = ErrorCodes.codes[domainName]?[codeName] else {
            preconditionFailure("Unknown error name: \(domainName).\(codeName)")
        }
        return NSError(domain: domain, code: code)
    }
}
#endif
