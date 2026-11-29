//
//  Frequency.swift
//  HouseReminders
//

/// A number of days from 1 to 365 (S02-R3.2).
nonisolated struct DayCount: Equatable, Sendable {
    static let range = 1...365

    let value: Int

    init?(_ value: Int) {
        guard Self.range.contains(value) else { return nil }
        self.value = value
    }
}

/// How often a chore repeats (S02-R3.1).
nonisolated enum Frequency: Equatable, Sendable {
    case daily
    case weekly
    case everyNDays(DayCount)

    var intervalDays: Int {
        switch self {
        case .daily: 1
        case .weekly: 7
        case let .everyNDays(days): days.value
        }
    }
}
