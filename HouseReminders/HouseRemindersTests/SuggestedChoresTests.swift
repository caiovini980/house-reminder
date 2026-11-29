//
//  SuggestedChoresTests.swift
//  HouseRemindersTests
//

import Testing
@testable import HouseReminders

struct SuggestedChoresTests {
    @Test func titlesInOrder() {
        #expect(SuggestedChores.all.map(\.title) == [
            "Lavar a louça", "Varrer a casa", "Passear com o cachorro de manhã",
            "Passear com o cachorro à noite", "Limpar banheiro", "Arrumar a cama", "Lavar roupas",
        ])
    }

    @Test func frequenciesInOrder() {
        #expect(SuggestedChores.all.map(\.frequency) == [.daily, .weekly, .daily, .daily, .weekly, .daily, .weekly])
    }

    @Test func everyTitleIsValidAsWritten() throws {
        for suggestion in SuggestedChores.all {
            #expect(try ChoreTitle(suggestion.title).text == suggestion.title)
        }
    }
}
