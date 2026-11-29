//
//  AppCalendar.swift
//  HouseReminders
//

import Foundation

/// The calendar every date rule uses, whatever calendar the device is set to (S02-R1.4).
nonisolated enum AppCalendar {
    static let monday = 2

    static func gregorian(timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        calendar.firstWeekday = monday
        return calendar
    }
}
