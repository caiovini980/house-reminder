//
//  SignInFailureTests.swift
//  HouseRemindersTests
//

import Foundation
import Testing
@testable import HouseReminders

/// S01-R6.3: each sign-in failure cause maps to its description from the S01-R5.5 table.
/// Error codes are read from `ErrorCodes` by name, never written here as numbers.
struct SignInFailureTests {

    struct Case: Sendable, CustomTestStringConvertible {
        let domainName: String
        let codeName: String
        let expected: SignInFailure
        let fullMessage: String

        var testDescription: String { "\(domainName).\(codeName)" }
    }

    static let noNetwork = "Não foi possível conectar. Sem internet."
    static let anonymousDisabled = "Não foi possível conectar. Login anônimo desativado no Firebase."
    static let tooManyRequests = "Não foi possível conectar. Muitas tentativas. Aguarde um pouco e tente de novo."
    static let cancelled = "Não foi possível conectar. O login foi cancelado."
    static let unexpected = "Não foi possível conectar. Erro inesperado."

    static let cases: [Case] = [
        Case(domainName: "firebaseAuth", codeName: "networkError", expected: .noNetwork, fullMessage: noNetwork),
        Case(domainName: "url", codeName: "notConnectedToInternet", expected: .noNetwork, fullMessage: noNetwork),
        Case(domainName: "url", codeName: "dataNotAllowed", expected: .noNetwork, fullMessage: noNetwork),
        Case(domainName: "url", codeName: "timedOut", expected: .noNetwork, fullMessage: noNetwork),
        Case(domainName: "firebaseAuth", codeName: "operationNotAllowed", expected: .anonymousDisabled, fullMessage: anonymousDisabled),
        Case(domainName: "firebaseAuth", codeName: "adminRestrictedOperation", expected: .anonymousDisabled, fullMessage: anonymousDisabled),
        Case(domainName: "firebaseAuth", codeName: "tooManyRequests", expected: .tooManyRequests, fullMessage: tooManyRequests),
        Case(domainName: "url", codeName: "cancelled", expected: .cancelled, fullMessage: cancelled),
    ]

    @Test("Maps each known error to its cause and message", arguments: cases)
    func mapsKnownErrorToMessage(_ testCase: Case) throws {
        let domain = try #require(ErrorCodes.domains[testCase.domainName])
        let code = try #require(ErrorCodes.codes[testCase.domainName]?[testCase.codeName])

        let failure = SignInFailure(domain: domain, code: code)

        #expect(failure == testCase.expected)
        #expect(failure.fullMessage == testCase.fullMessage)
    }

    @Test("Maps any other error to unexpected")
    func mapsUnknownErrorToUnexpected() throws {
        // A Firebase Auth code we don't handle, and a domain we don't know.
        let authDomain = try #require(ErrorCodes.domains["firebaseAuth"])
        let unhandledAuth = SignInFailure(domain: authDomain, code: 0)
        #expect(unhandledAuth == .unexpected(domain: authDomain, code: 0))
        #expect(unhandledAuth.fullMessage == Self.unexpected)

        let otherDomain = SignInFailure(domain: "SomeOtherDomain", code: 42)
        #expect(otherDomain == .unexpected(domain: "SomeOtherDomain", code: 42))
        #expect(otherDomain.fullMessage == Self.unexpected)
    }

    @Test("Every rule refers to a domain and code that exist in ErrorCodes")
    func everyRuleNameExists() {
        for rule in SignInFailure.rules {
            #expect(ErrorCodes.domains[rule.domainName] != nil, "Unknown domain name: \(rule.domainName)")
            #expect(ErrorCodes.codes[rule.domainName]?[rule.codeName] != nil, "Unknown code name: \(rule.domainName).\(rule.codeName)")
        }
    }

    @Test("Builds the failure from an Error value")
    func buildsFromError() throws {
        let domain = try #require(ErrorCodes.domains["url"])
        let code = try #require(ErrorCodes.codes["url"]?["notConnectedToInternet"])
        #expect(SignInFailure(error: NSError(domain: domain, code: code)) == .noNetwork)
    }

    @Test("Maps Swift task cancellation to cancelled")
    func mapsTaskCancellation() {
        let failure = SignInFailure(error: CancellationError())
        #expect(failure == .cancelled)
        #expect(failure.fullMessage == Self.cancelled)
    }

    @Test("Shows the error code only for unexpected errors (S01-R5.7)")
    func debugCodeOnlyForUnexpected() {
        #expect(SignInFailure.unexpected(domain: "SomeOtherDomain", code: 42).debugCode == "SomeOtherDomain 42")
        #expect(SignInFailure.noNetwork.debugCode == nil)
        #expect(SignInFailure.anonymousDisabled.debugCode == nil)
        #expect(SignInFailure.tooManyRequests.debugCode == nil)
        #expect(SignInFailure.cancelled.debugCode == nil)
    }
}
