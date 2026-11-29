//
//  SignInFailure.swift
//  HouseReminders
//

import Foundation

/// Why anonymous sign-in failed, with the pt-BR text shown to the member (S01-R5.5).
///
/// Built from an error's `domain` and `code` so the domain layer and its tests
/// don't depend on Firebase (design S01-D3). The codes themselves live in `ErrorCodes`.
nonisolated enum SignInFailure: Equatable, Sendable {
    case noNetwork
    case anonymousDisabled
    case tooManyRequests
    case cancelled
    case unexpected(domain: String, code: Int)

    /// Which named error code means which failure. Names refer to entries in `ErrorCodes`.
    static let rules: [(domainName: String, codeName: String, failure: SignInFailure)] = [
        ("firebaseAuth", "networkError", .noNetwork),
        ("url", "notConnectedToInternet", .noNetwork),
        ("url", "dataNotAllowed", .noNetwork),
        ("url", "timedOut", .noNetwork),
        ("firebaseAuth", "operationNotAllowed", .anonymousDisabled),
        ("firebaseAuth", "adminRestrictedOperation", .anonymousDisabled),
        ("firebaseAuth", "tooManyRequests", .tooManyRequests),
        ("url", "cancelled", .cancelled),
    ]

    init(domain: String, code: Int) {
        let rule = Self.rules.first {
            ErrorCodes.matches(domain: domain, code: code, domainName: $0.domainName, codeName: $0.codeName)
        }
        self = rule?.failure ?? .unexpected(domain: domain, code: code)
    }

    init(error: Error) {
        if error is CancellationError {
            self = .cancelled
            return
        }
        let error = error as NSError
        self.init(domain: error.domain, code: error.code)
    }

    /// The cause, shown after "Não foi possível conectar."
    var message: String {
        switch self {
        case .noNetwork: "Sem internet."
        case .anonymousDisabled: "Login anônimo desativado no Firebase."
        case .tooManyRequests: "Muitas tentativas. Aguarde um pouco e tente de novo."
        case .cancelled: "O login foi cancelado."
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
