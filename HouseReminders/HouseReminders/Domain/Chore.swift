//
//  Chore.swift
//  HouseReminders
//

import Foundation

/// A recurring thing to do. Its status is derived by `ChoreStatus`, never stored.
nonisolated struct Chore: Equatable, Sendable {
    let id: String
    var title: ChoreTitle
    var frequency: Frequency
    var dueDate: Date
    var claimedBy: String?
    var claimedAt: Date?
    var lastCompletedAt: Date?
    let createdBy: String
    let createdAt: Date
}
