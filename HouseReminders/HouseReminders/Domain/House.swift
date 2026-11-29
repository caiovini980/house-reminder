//
//  House.swift
//  HouseReminders
//

/// The shared group the members belong to.
nonisolated struct House: Equatable, Sendable {
    static let memberLimit = 2
    static let defaultName = "Nossa casa"

    let id: String
    let name: String
    let inviteCode: InviteCode
    let memberIds: [String]

    var isFull: Bool { memberIds.count >= Self.memberLimit }
}
