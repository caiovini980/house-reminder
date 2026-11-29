//
//  ModelTests.swift
//  HouseRemindersTests
//

import Foundation
import Testing
@testable import HouseReminders

struct ModelTests {
    private func house(_ memberIds: [String]) throws -> House {
        House(id: "h", name: House.defaultName, inviteCode: try #require(InviteCode(typed: "ABC234")), memberIds: memberIds)
    }

    @Test func newHouseName() throws {
        #expect(try house([]).name == "Nossa casa")
    }

    @Test func houseIsFullWithTwoMembers() throws {
        #expect(try !house([]).isFull)
        #expect(try !house(["a"]).isFull)
        #expect(try house(["a", "b"]).isFull)
        #expect(try house(["a", "b", "c"]).isFull)
    }

    @Test func storedColorNames() {
        #expect(MemberColor.allCases.map(\.rawValue) == ["blue", "green", "orange", "pink", "purple", "teal"])
    }

    @Test func completionKeepsTheTitleItHad() throws {
        let day = TestDates.date(2026, 3, 10)
        var chore = Chore(
            id: "c", title: try ChoreTitle("Varrer"), frequency: .daily, dueDate: day,
            createdBy: "a", createdAt: day
        )
        let completion = Completion(id: "x", of: chore, by: "a", at: day)
        chore.title = try ChoreTitle("Varrer a casa")
        #expect(completion == Completion(id: "x", choreId: "c", choreTitle: "Varrer", memberId: "a", completedAt: day))
    }

    /// Compiles only if the models aren't tied to the main actor (S02-R1.2).
    @Test nonisolated func modelsAreUsableOffTheMainActor() async {
        let isFull = await Task.detached {
            House(id: "h", name: "n", inviteCode: InviteCode(typed: "ABC234")!, memberIds: ["a", "b"]).isFull
        }.value
        #expect(isFull)
    }
}
