//
//  DueDateCalculatorTests.swift
//  HouseRemindersTests
//

import Foundation
import Testing
@testable import HouseReminders

struct DueDateCalculatorTests {
    private func rules(_ timeZone: TimeZone = TestDates.saoPaulo) -> DueDateCalculator {
        DueDateCalculator(calendar: AppCalendar.gregorian(timeZone: timeZone))
    }

    private func every(_ days: Int) -> Frequency { .everyNDays(DayCount(days)!) }

    @Test(arguments: [0, 12, 23])
    func newChoreIsDueAtTheStartOfToday(_ hour: Int) {
        #expect(rules().dueDateForNewChore(now: TestDates.date(2026, 3, 10, hour, 30)) == TestDates.date(2026, 3, 10))
    }

    @Test func eachFrequencyCountsFromTheCompletionDay() {
        let done = TestDates.date(2026, 3, 10, 15, 45)
        #expect(rules().dueDate(afterCompletionAt: done, frequency: .daily) == TestDates.date(2026, 3, 11))
        #expect(rules().dueDate(afterCompletionAt: done, frequency: .weekly) == TestDates.date(2026, 3, 17))
        #expect(rules().dueDate(afterCompletionAt: done, frequency: every(3)) == TestDates.date(2026, 3, 13))
        #expect(rules().dueDate(afterCompletionAt: done, frequency: every(365)) == TestDates.date(2027, 3, 10))
    }

    @Test func firstAndLastSecondOfADayGiveTheSameDueDate() {
        let expected = TestDates.date(2026, 3, 11)
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2026, 3, 10), frequency: .daily) == expected)
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2026, 3, 10, 23, 59, 59), frequency: .daily) == expected)
    }

    @Test func lateAndEarlyCompletionsCountFromWhenItWasDone() {
        // Due on the 10th: done late on the 14th, then early on the 8th.
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2026, 3, 14, 9), frequency: .weekly) == TestDates.date(2026, 3, 21))
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2026, 3, 8, 9), frequency: .weekly) == TestDates.date(2026, 3, 15))
    }

    @Test func crossesMonthYearAndLeapDay() {
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2026, 1, 31, 9), frequency: .daily) == TestDates.date(2026, 2, 1))
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2026, 12, 31, 9), frequency: .daily) == TestDates.date(2027, 1, 1))
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2028, 2, 28, 9), frequency: .daily) == TestDates.date(2028, 2, 29))
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2027, 2, 28, 9), frequency: .daily) == TestDates.date(2027, 3, 1))
    }

    @Test func daylightSavingInLondon() {
        let london = rules(TestDates.london)
        // 29 March 2026 has 23 hours and 25 October 2026 has 25.
        #expect(london.dueDate(afterCompletionAt: TestDates.date(2026, 3, 29, 12, in: TestDates.london), frequency: .daily)
            == TestDates.date(2026, 3, 30, in: TestDates.london))
        #expect(london.dueDate(afterCompletionAt: TestDates.date(2026, 10, 25, 12, in: TestDates.london), frequency: .daily)
            == TestDates.date(2026, 10, 26, in: TestDates.london))
    }

    @Test func dayWithoutMidnight() {
        // São Paulo, 4 November 2018 started at 01:00, which is 03:00 UTC.
        let start = TestDates.date(2018, 11, 4, 3, in: TestDates.utc)
        #expect(rules().dueDateForNewChore(now: TestDates.date(2018, 11, 4, 12)) == start)
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2018, 11, 3, 12), frequency: .daily) == start)
        // The next day starts at 00:00, which is 02:00 UTC.
        #expect(rules().dueDate(afterCompletionAt: TestDates.date(2018, 11, 4, 12), frequency: .daily)
            == TestDates.date(2018, 11, 5, 2, in: TestDates.utc))
    }

    @Test func usesTheDayInItsOwnTimeZone() {
        // 01:00 UTC on the 11th is still the 10th in São Paulo.
        let done = TestDates.date(2026, 3, 11, 1, in: TestDates.utc)
        #expect(rules().dueDate(afterCompletionAt: done, frequency: .daily) == TestDates.date(2026, 3, 11))
        #expect(rules(TestDates.utc).dueDate(afterCompletionAt: done, frequency: .daily) == TestDates.date(2026, 3, 12, in: TestDates.utc))
    }

    @Test func editedFrequencyCountsFromTheLastCompletion() {
        let last = TestDates.date(2026, 3, 1, 20), now = TestDates.date(2026, 3, 10, 9)
        #expect(rules().dueDate(afterChangingTo: .weekly, lastCompletedAt: last, now: now) == TestDates.date(2026, 3, 8))
        #expect(rules().dueDate(afterChangingTo: every(30), lastCompletedAt: last, now: now) == TestDates.date(2026, 3, 31))
    }

    @Test func editedFrequencyOfANeverCompletedChoreIsDueToday() {
        let now = TestDates.date(2026, 3, 10, 9)
        #expect(rules().dueDate(afterChangingTo: .weekly, lastCompletedAt: nil, now: now) == TestDates.date(2026, 3, 10))
    }
}
