//
//  Member.swift
//  HouseReminders
//

/// One of the people in the house. The id is the Firebase uid.
nonisolated struct Member: Equatable, Sendable {
    let id: String
    let name: String
    let color: MemberColor
}

/// Stored by its raw value, so renaming a case would break saved data.
nonisolated enum MemberColor: String, CaseIterable, Equatable, Sendable {
    case blue, green, orange, pink, purple, teal
}
