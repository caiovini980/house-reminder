//
//  ChoreStatus.swift
//  HouseReminders
//

import Foundation

/// How a chore looks to one member at one moment (S02-R6).
nonisolated enum ChoreStatus: Equatable, Sendable {
    case mine
    case partner(memberId: String)
    case available
    case upcoming(dueDate: Date)

    /// The claim is checked first, so a claimed chore never becomes available on its own.
    init(of chore: Chore, for memberId: String, now: Date) {
        if let claimedBy = chore.claimedBy {
            self = claimedBy == memberId ? .mine : .partner(memberId: claimedBy)
        } else if chore.dueDate <= now {
            self = .available
        } else {
            self = .upcoming(dueDate: chore.dueDate)
        }
    }

    var isClaimable: Bool {
        switch self {
        case .available, .upcoming: true
        case .mine, .partner: false
        }
    }
}
