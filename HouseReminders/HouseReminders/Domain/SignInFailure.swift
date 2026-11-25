//
//  SignInFailure.swift
//  HouseReminders
//

import Foundation

/// Why anonymous sign-in failed, with the pt-BR text shown to the member (S01-R5.5).
///
/// Built from an error's `domain` and `code` so the domain layer and its tests
/// don't depend on Firebase (design S01-D3).
nonisolated enum SignInFailure: Equatable, Sendable {
    case noNetwork
    case anonymousDisabled
    case tooManyRequests
    case unexpected(domain: String, code: Int)

    /// Error domains and codes we recognize.
    ///
    /// Firebase codes mirror `AuthErrorCode` in FirebaseAuth; URL codes mirror `URLError.Code`.
    enum Codes {
        static let firebaseAuthDomain = "FIRAuthErrorDomain"
        static let networkError = 17020            // AuthErrorCode.networkError
        static let operationNotAllowed = 17006     // AuthErrorCode.operationNotAllowed
        static let adminRestrictedOperation = 17085 // AuthErrorCode.adminRestrictedOperation
        static let tooManyRequests = 17010         // AuthErrorCode.tooManyRequests

        static let urlDomain = NSURLErrorDomain
        static let urlNoConnection: Set<Int> = [
            NSURLErrorNotConnectedToInternet,      // -1009
            NSURLErrorDataNotAllowed,              // -1020
            NSURLErrorTimedOut,                    // -1001
        ]
    }

    init(domain: String, code: Int) {
        switch (domain, code) {
        case (Codes.firebaseAuthDomain, Codes.networkError):
            self = .noNetwork
        case (Codes.urlDomain, let code) where Codes.urlNoConnection.contains(code):
            self = .noNetwork
        case (Codes.firebaseAuthDomain, Codes.operationNotAllowed),
             (Codes.firebaseAuthDomain, Codes.adminRestrictedOperation):
            self = .anonymousDisabled
        case (Codes.firebaseAuthDomain, Codes.tooManyRequests):
            self = .tooManyRequests
        default:
            self = .unexpected(domain: domain, code: code)
        }
    }

    init(error: Error) {
        let error = error as NSError
        self.init(domain: error.domain, code: error.code)
    }

    /// The cause, shown after "Não foi possível conectar."
    var message: String {
        switch self {
        case .noNetwork: "Sem internet."
        case .anonymousDisabled: "Login anônimo desativado no Firebase."
        case .tooManyRequests: "Muitas tentativas. Aguarde um pouco e tente de novo."
        case .unexpected: "Erro inesperado."
        }
    }

    /// The full text shown on the error screen, e.g. "Não foi possível conectar. Sem internet."
    var fullMessage: String {
        "Não foi possível conectar. \(message)"
    }

    /// The underlying error, shown only in Debug builds for unexpected errors (S01-R5.7).
    var debugCode: String? {
        guard case let .unexpected(domain, code) = self else { return nil }
        return "\(domain) \(code)"
    }
}
