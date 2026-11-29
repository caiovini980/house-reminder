//
//  HouseErrorTests.swift
//  HouseRemindersTests
//

import Testing
@testable import HouseReminders

struct HouseErrorTests {
    @Test func messages() {
        #expect(HouseError.allCases.map(\.message) == [
            "Código não encontrado. Confira e tente de novo.",
            "Essa casa já tem 2 membros.",
            "Essa tarefa já foi pega.",
            "Essa tarefa está com outra pessoa.",
            "Sem conexão. Tente novamente quando estiver online.",
            "Algo deu errado. Tente novamente.",
        ])
    }
}
