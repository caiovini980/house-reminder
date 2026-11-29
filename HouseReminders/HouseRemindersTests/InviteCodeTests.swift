//
//  InviteCodeTests.swift
//  HouseRemindersTests
//

import Testing
@testable import HouseReminders

struct InviteCodeTests {
    /// Gives the same sequence for the same seed.
    private struct FixedGenerator: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }

    private let expectedAlphabet = Set("ABCDEFGHJKMNPQRSTUVWXYZ23456789")

    @Test func generatesValidCodesFromTheWholeAlphabet() {
        var generator = FixedGenerator(state: 1)
        var used: Set<Character> = []
        for _ in 0..<2_000 {
            let code = InviteCode.generate(using: &generator)
            #expect(code.text.count == 6)
            #expect(InviteCode(typed: code.text) == code)
            used.formUnion(code.text)
        }
        #expect(used == expectedAlphabet)
    }

    @Test func sameGeneratorGivesTheSameCode() {
        var first = FixedGenerator(state: 7), second = FixedGenerator(state: 7), other = FixedGenerator(state: 8)
        let code = InviteCode.generate(using: &first)
        #expect(InviteCode.generate(using: &second) == code)
        #expect(InviteCode.generate(using: &other) != code)
    }

    @Test(arguments: ["ABC234", " ABC234 ", "\nabc234\t", "aBc234"])
    func cleansUpTypedCodes(_ typed: String) {
        #expect(InviteCode(typed: typed)?.text == "ABC234")
    }

    @Test(arguments: ["", "   ", "ABC23", "ABC2345", "ABC 23", "ABC-23", "ABC230", "ABC231", "ABCO23", "ABCI23", "ABCL23", "ÁBC234", "ABC23🧹"])
    func rejectsImpossibleCodes(_ typed: String) {
        #expect(InviteCode(typed: typed) == nil)
    }
}
