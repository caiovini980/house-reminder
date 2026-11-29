//
//  AppCalendarTests.swift
//  HouseRemindersTests
//

import Foundation
import Testing
@testable import HouseReminders

struct AppCalendarTests {
    @Test func isGregorianAndStartsOnMonday() {
        let calendar = AppCalendar.gregorian(timeZone: TestDates.utc)
        #expect(calendar.identifier == Calendar.Identifier.gregorian)
        #expect(calendar.firstWeekday == 2)
    }

    @Test(arguments: [TestDates.utc, TestDates.saoPaulo, TestDates.london])
    func usesTheGivenTimeZone(_ timeZone: TimeZone) {
        #expect(AppCalendar.gregorian(timeZone: timeZone).timeZone == timeZone)
    }
}
