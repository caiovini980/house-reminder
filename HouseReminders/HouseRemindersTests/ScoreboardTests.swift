//
//  ScoreboardTests.swift
//  HouseRemindersTests
//

import Foundation
import Testing
@testable import HouseReminders

struct ScoreboardTests {
    // Wednesday, 11 March 2026. Its week is Monday the 9th to Sunday the 15th.
    private let now = TestDates.date(2026, 3, 11, 12)

    private func done(_ id: String, _ date: Date, by memberId: String = "a") -> Completion {
        Completion(id: id, choreId: "c", choreTitle: "Varrer", memberId: memberId, completedAt: date)
    }

    private func board(
        _ completions: [Completion], _ period: ScorePeriod, now: Date? = nil, calendar: Calendar? = nil
    ) -> Scoreboard {
        Scoreboard(
            completions: completions, memberIds: ["a", "b"], period: period, now: now ?? self.now,
            calendar: calendar ?? AppCalendar.gregorian(timeZone: TestDates.saoPaulo)
        )
    }

    private func ids(_ board: Scoreboard) -> [String] { board.history.map(\.id) }

    @Test func weekGoesFromMondayToSunday() {
        let all = [
            done("sunday-before", TestDates.date(2026, 3, 8, 23, 59, 59)),
            done("monday-start", TestDates.date(2026, 3, 9)),
            done("sunday-end", TestDates.date(2026, 3, 15, 23, 59, 59)),
            done("next-monday", TestDates.date(2026, 3, 16)),
        ]
        #expect(ids(board(all, .week)) == ["sunday-end", "monday-start"])
        #expect(ids(board(all, .week, now: TestDates.date(2026, 3, 16))) == ["next-monday"])
    }

    @Test func sundayBelongsToTheWeekThatStartedOnMonday() {
        let monday = [done("monday", TestDates.date(2026, 3, 9, 8))]
        #expect(ids(board(monday, .week, now: TestDates.date(2026, 3, 15, 22))) == ["monday"])
    }

    @Test func weekStartsOnMondayEvenWithASundayFirstCalendar() {
        var sundayFirst = Calendar(identifier: .gregorian)
        sundayFirst.timeZone = TestDates.saoPaulo
        sundayFirst.firstWeekday = 1
        let sunday = [done("sunday", TestDates.date(2026, 3, 8, 12))]
        #expect(ids(board(sunday, .week, calendar: sundayFirst)) == [])
    }

    @Test func weekCrossesTheYear() {
        // Monday 29 December 2025 to Sunday 4 January 2026.
        let all = [done("december", TestDates.date(2025, 12, 29)), done("january", TestDates.date(2026, 1, 4, 23))]
        #expect(ids(board(all, .week, now: TestDates.date(2026, 1, 1))) == ["january", "december"])
    }

    @Test func monthGoesFromItsFirstToItsLastInstant() {
        let all = [
            done("february", TestDates.date(2026, 2, 28, 23, 59, 59)),
            done("first", TestDates.date(2026, 3, 1)),
            done("last", TestDates.date(2026, 3, 31, 23, 59, 59)),
            done("april", TestDates.date(2026, 4, 1)),
        ]
        #expect(ids(board(all, .month)) == ["last", "first"])
    }

    @Test func allTimeHasNoBounds() {
        let all = [done("old", TestDates.date(2001, 1, 1)), done("future", TestDates.date(2050, 1, 1))]
        #expect(ids(board(all, .allTime)) == ["future", "old"])
    }

    @Test func periodsUseTheGivenTimeZone() {
        // 01:00 UTC on Monday the 9th is still Sunday in São Paulo.
        let all = [done("x", TestDates.date(2026, 3, 9, 1, in: TestDates.utc))]
        #expect(ids(board(all, .week)) == [])
        #expect(ids(board(all, .week, calendar: AppCalendar.gregorian(timeZone: TestDates.utc))) == ["x"])
    }

    @Test func pointsAreCompletionsPerMember() {
        let all = [done("1", now), done("2", now), done("3", now, by: "b"), done("old", TestDates.date(2026, 2, 1), by: "b")]
        #expect(board(all, .week).points == ["a": 2, "b": 1])
        #expect(board(all, .allTime).points == ["a": 2, "b": 2])
    }

    @Test func everyMemberAppearsEvenWithZero() {
        #expect(board([], .week).points == ["a": 0, "b": 0])
        #expect(board([done("1", now)], .week).points == ["a": 1, "b": 0])
    }

    @Test func unknownMemberStaysInHistoryWithoutPoints() {
        let result = board([done("1", now, by: "stranger")], .week)
        #expect(ids(result) == ["1"])
        #expect(result.points == ["a": 0, "b": 0])
    }

    @Test func historyIsNewestFirstWithAFixedOrderForTies() {
        let all = [done("b", now), done("older", now.addingTimeInterval(-1)), done("c", now), done("a", now)]
        #expect(ids(board(all, .week)) == ["a", "b", "c", "older"])
        #expect(ids(board(all.reversed(), .week)) == ["a", "b", "c", "older"])
    }

    @Test func periodsAndDefault() {
        #expect(ScorePeriod.allCases == [.week, .month, .allTime])
        #expect(ScorePeriod.initial == .week)
    }
}
