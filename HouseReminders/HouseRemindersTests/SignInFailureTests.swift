//
//  SignInFailureTests.swift
//  HouseRemindersTests
//

import Foundation
import Testing
@testable import HouseReminders

/// S01-R6.3: each sign-in failure cause maps to its description from the S01-R5.5 table.
struct SignInFailureTests {

    struct Case: Sendable, CustomTestStringConvertible {
        let domain: String
        let code: Int
        let expected: SignInFailure
        let fullMessage: String

        var testDescription: String { "\(domain) \(code)" }
    }

    static let auth = "FIRAuthErrorDomain"
    static let url = NSURLErrorDomain

    static let cases: [Case] = [
        // No network connection
        Case(domain: auth, code: 17020, expected: .noNetwork,
             fullMessage: "Não foi possível conectar. Sem internet."),
        Case(domain: url, code: NSURLErrorNotConnectedToInternet, expected: .noNetwork,
             fullMessage: "Não foi possível conectar. Sem internet."),
        Case(domain: url, code: NSURLErrorDataNotAllowed, expected: .noNetwork,
             fullMessage: "Não foi possível conectar. Sem internet."),
        Case(domain: url, code: NSURLErrorTimedOut, expected: .noNetwork,
             fullMessage: "Não foi possível conectar. Sem internet."),
        // Anonymous sign-in disabled in the Firebase console
        Case(domain: auth, code: 17006, expected: .anonymousDisabled,
             fullMessage: "Não foi possível conectar. Login anônimo desativado no Firebase."),
        Case(domain: auth, code: 17085, expected: .anonymousDisabled,
             fullMessage: "Não foi possível conectar. Login anônimo desativado no Firebase."),
        // Too many attempts
        Case(domain: auth, code: 17010, expected: .tooManyRequests,
             fullMessage: "Não foi possível conectar. Muitas tentativas. Aguarde um pouco e tente de novo."),
        // Anything else
        Case(domain: auth, code: 17999, expected: .unexpected(domain: auth, code: 17999),
             fullMessage: "Não foi possível conectar. Erro inesperado."),
        Case(domain: "SomeOtherDomain", code: 42, expected: .unexpected(domain: "SomeOtherDomain", code: 42),
             fullMessage: "Não foi possível conectar. Erro inesperado."),
    ]

    @Test("Maps each error to its cause and message", arguments: cases)
    func mapsErrorToMessage(_ testCase: Case) {
        let failure = SignInFailure(domain: testCase.domain, code: testCase.code)
        #expect(failure == testCase.expected)
        #expect(failure.fullMessage == testCase.fullMessage)
    }

    @Test("Builds the failure from an Error value")
    func buildsFromError() {
        let error = NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet)
        #expect(SignInFailure(error: error) == .noNetwork)
    }

    @Test("Shows the error code only for unexpected errors (S01-R5.7)")
    func debugCodeOnlyForUnexpected() {
        #expect(SignInFailure.unexpected(domain: "SomeOtherDomain", code: 42).debugCode == "SomeOtherDomain 42")
        #expect(SignInFailure.noNetwork.debugCode == nil)
        #expect(SignInFailure.anonymousDisabled.debugCode == nil)
        #expect(SignInFailure.tooManyRequests.debugCode == nil)
    }
}
