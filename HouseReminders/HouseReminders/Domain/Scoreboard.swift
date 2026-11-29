//
//  Scoreboard.swift
//  HouseReminders
//

import Foundation

nonisolated enum ScorePeriod: CaseIterable, Equatable, Sendable {
    case week
    case month
    case allTime

    static let initial = ScorePeriod.week
}

/// Who did how much in a period (S02-R7).
nonisolated struct Scoreboard: Equatable, Sendable {
    /// Completions in the period, newest first.
    let history: [Completion]
    /// Points by member id. Every member of the house is present, even with 0.
    let points: [String: Int]

    /// Use `AppCalendar.gregorian(timeZone:)` for the calendar.
    init(completions: [Completion], memberIds: [String], period: ScorePeriod, now: Date, calendar: Calendar) {
        let interval = Self.interval(of: period, now: now, calendar: calendar)
        history = completions
            .filter { Self.counts($0, in: interval) }
            .sorted(by: Self.isNewer)

        var points: [String: Int] = [:]
        for memberId in memberIds { points[memberId] = 0 }
        for completion in history { points[completion.memberId]? += 1 }
        self.points = points
    }

    /// `nil` means no bounds.
    private static func interval(of period: ScorePeriod, now: Date, calendar: Calendar) -> DateInterval? {
        var calendar = calendar
        calendar.firstWeekday = AppCalendar.monday
        return switch period {
        case .week: calendar.dateInterval(of: .weekOfYear, for: now)
        case .month: calendar.dateInterval(of: .month, for: now)
        case .allTime: nil
        }
    }

    /// The end is excluded: `DateInterval.contains` would count it in two periods.
    private static func counts(_ completion: Completion, in interval: DateInterval?) -> Bool {
        guard let interval else { return true }
        return interval.start <= completion.completedAt && completion.completedAt < interval.end
    }

    /// Newest first; the id gives completions at the same instant a fixed order.
    private static func isNewer(_ first: Completion, _ second: Completion) -> Bool {
        if first.completedAt != second.completedAt { return first.completedAt > second.completedAt }
        return first.id < second.id
    }
}
