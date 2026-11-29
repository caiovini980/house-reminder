//
//  ErrorCodes.swift
//  HouseReminders
//

import Foundation

/// Every error domain and code the app recognizes, written exactly once.
///
/// Each dictionary entry is `code name: code value`. Code that needs a value
/// reads it from here by name (for example `ErrorCodes.codes["firebaseAuth"]?["networkError"]`).
/// Firebase values mirror `AuthErrorCode` in FirebaseAuth; URL values mirror `URLError.Code`.
/// This file must not import Firebase (design S01-D3).
nonisolated enum ErrorCodes {

    /// Error domain name: domain string reported by `NSError.domain`.
    static let domains: [String: String] = [
        "firebaseAuth": "FIRAuthErrorDomain",
        "url": NSURLErrorDomain,
    ]

    /// Error domain name: (code name: code value).
    static let codes: [String: [String: Int]] = [
        "firebaseAuth": [
            "operationNotAllowed": 17006,       // AuthErrorCode.operationNotAllowed
            "tooManyRequests": 17010,           // AuthErrorCode.tooManyRequests
            "networkError": 17020,              // AuthErrorCode.networkError
            "adminRestrictedOperation": 17085,  // AuthErrorCode.adminRestrictedOperation
        ],
        "url": [
            "cancelled": NSURLErrorCancelled,                          // -999
            "timedOut": NSURLErrorTimedOut,                            // -1001
            "notConnectedToInternet": NSURLErrorNotConnectedToInternet, // -1009
            "dataNotAllowed": NSURLErrorDataNotAllowed,                // -1020
        ],
    ]

    /// Whether an error's `domain` and `code` match the named code.
    /// Returns `false` if either name is unknown.
    static func matches(domain: String, code: Int, domainName: String, codeName: String) -> Bool {
        guard let expectedDomain = domains[domainName],
              let expectedCode = codes[domainName]?[codeName] else { return false }
        return domain == expectedDomain && code == expectedCode
    }
}
