//
//  FrequencyTests.swift
//  HouseRemindersTests
//

import Testing
@testable import HouseReminders

struct FrequencyTests {
    @Test(arguments: [1, 2, 364, 365])
    func acceptsDayCountsInRange(_ value: Int) {
        #expect(DayCount(value)?.value == value)
    }

    @Test(arguments: [Int.min, -1, 0, 366, Int.max])
    func rejectsDayCountsOutOfRange(_ value: Int) {
        #expect(DayCount(value) == nil)
    }

    @Test func intervals() throws {
        #expect(Frequency.daily.intervalDays == 1)
        #expect(Frequency.weekly.intervalDays == 7)
        #expect(Frequency.everyNDays(try #require(DayCount(3))).intervalDays == 3)
    }

    @Test func keepsItsKind() throws {
        #expect(Frequency.everyNDays(try #require(DayCount(1))) != .daily)
        #expect(Frequency.everyNDays(try #require(DayCount(7))) != .weekly)
    }
}
