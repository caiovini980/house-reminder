//
//  TestDates.swift
//  HouseRemindersTests
//

import Foundation
@testable import HouseReminders

/// Fixed time zones and dates, so tests pass on any machine, date and region (S02-R11.2).
enum TestDates {
    static let utc = TimeZone(secondsFromGMT: 0)!
    static let saoPaulo = TimeZone(identifier: "America/Sao_Paulo")!
    static let london = TimeZone(identifier: "Europe/London")!

    /// A wall-clock moment in a time zone.
    static func date(
        _ year: Int, _ month: Int, _ day: Int,
        _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0,
        in timeZone: TimeZone = saoPaulo
    ) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.date(from: DateComponents(
            year: year, month: month, day: day, hour: hour, minute: minute, second: second
        ))!
    }
}
