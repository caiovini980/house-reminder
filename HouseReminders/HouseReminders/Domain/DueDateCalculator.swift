//
//  DueDateCalculator.swift
//  HouseReminders
//

import Foundation

/// When a chore becomes available again (S02-R5). Every due date is the start of a day.
nonisolated struct DueDateCalculator: Equatable, Sendable {
    /// Use `AppCalendar.gregorian(timeZone:)`.
    let calendar: Calendar

    func dueDateForNewChore(now: Date) -> Date {
        calendar.startOfDay(for: now)
    }

    /// Counts from the day it was done, whether on time, late or early.
    func dueDate(afterCompletionAt completedAt: Date, frequency: Frequency) -> Date {
        let completionDay = calendar.startOfDay(for: completedAt)
        guard let dueDay = calendar.date(byAdding: .day, value: frequency.intervalDays, to: completionDay) else {
            preconditionFailure("The calendar can't add \(frequency.intervalDays) days")
        }
        // A day without midnight starts at 01:00, and adding days to it keeps 01:00.
        return calendar.startOfDay(for: dueDay)
    }

    func dueDate(afterChangingTo frequency: Frequency, lastCompletedAt: Date?, now: Date) -> Date {
        guard let lastCompletedAt else { return dueDateForNewChore(now: now) }
        return dueDate(afterCompletionAt: lastCompletedAt, frequency: frequency)
    }
}
