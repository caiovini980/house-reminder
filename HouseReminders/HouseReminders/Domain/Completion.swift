//
//  Completion.swift
//  HouseReminders
//

import Foundation

/// The record that a member completed a chore.
nonisolated struct Completion: Equatable, Sendable {
    let id: String
    let choreId: String
    /// The title when it was completed, kept if the chore is renamed or deleted (S02-R2.4).
    let choreTitle: String
    let memberId: String
    let completedAt: Date
}

nonisolated extension Completion {
    init(id: String, of chore: Chore, by memberId: String, at completedAt: Date) {
        self.init(id: id, choreId: chore.id, choreTitle: chore.title.text, memberId: memberId, completedAt: completedAt)
    }
}
