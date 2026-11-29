//
//  ChoreStatusTests.swift
//  HouseRemindersTests
//

import Foundation
import Testing
@testable import HouseReminders

struct ChoreStatusTests {
    private let due = TestDates.date(2026, 3, 10)

    private func status(claimedBy: String?, now: Date) throws -> ChoreStatus {
        let chore = Chore(
            id: "c", title: try ChoreTitle("Varrer"), frequency: .daily, dueDate: due,
            claimedBy: claimedBy, createdBy: "me", createdAt: due
        )
        return ChoreStatus(of: chore, for: "me", now: now)
    }

    /// Long before, just before, exactly at, just after and long after the due date.
    private var moments: [Date] { [-864_000, -1, 0, 1, 864_000].map { due.addingTimeInterval($0) } }

    @Test func myClaimWinsWhateverTheDueDate() throws {
        for now in moments { #expect(try status(claimedBy: "me", now: now) == .mine) }
    }

    @Test(arguments: ["partner", "someone-not-in-the-house"])
    func anyOtherClaimIsThePartners(_ memberId: String) throws {
        for now in moments { #expect(try status(claimedBy: memberId, now: now) == .partner(memberId: memberId)) }
    }

    @Test func unclaimedIsAvailableFromItsDueDateOn() throws {
        #expect(try status(claimedBy: nil, now: due.addingTimeInterval(-1)) == .upcoming(dueDate: due))
        #expect(try status(claimedBy: nil, now: due) == .available)
        #expect(try status(claimedBy: nil, now: due.addingTimeInterval(1)) == .available)
    }

    @Test func onlyUnclaimedChoresAreClaimable() {
        #expect(ChoreStatus.available.isClaimable)
        #expect(ChoreStatus.upcoming(dueDate: due).isClaimable)
        #expect(!ChoreStatus.mine.isClaimable)
        #expect(!ChoreStatus.partner(memberId: "partner").isClaimable)
    }
}
