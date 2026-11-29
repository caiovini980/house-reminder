//
//  InviteCode.swift
//  HouseReminders
//

import Foundation

/// The code that lets the second member join a house (S02-R8).
nonisolated struct InviteCode: Equatable, Sendable {
    static let length = 6
    /// No look-alikes: 0/O and 1/I/L are left out.
    static let alphabet = Array("ABCDEFGHJKMNPQRSTUVWXYZ23456789")

    let text: String

    /// Cleans up what a member typed. `nil` means it can't be a code, so no lookup is needed.
    init?(typed: String) {
        let cleaned = typed.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard cleaned.count == Self.length, cleaned.allSatisfy(Self.alphabet.contains) else { return nil }
        text = cleaned
    }

    private init(generated: String) {
        text = generated
    }

    /// Pass the system's secure generator in the app, and a fixed one in tests.
    static func generate(using generator: inout some RandomNumberGenerator) -> InviteCode {
        var text = ""
        for _ in 0..<length {
            text.append(alphabet[Int.random(in: alphabet.indices, using: &generator)])
        }
        return InviteCode(generated: text)
    }
}
