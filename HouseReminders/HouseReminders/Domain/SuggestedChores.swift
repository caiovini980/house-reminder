//
//  SuggestedChores.swift
//  HouseReminders
//

/// Offered when a house is created (S02-R10). Titles are UI text, so they are in pt-BR.
nonisolated enum SuggestedChores {
    struct Suggestion: Equatable, Sendable {
        let title: String
        let frequency: Frequency
    }

    static let all = [
        Suggestion(title: "Lavar a louça", frequency: .daily),
        Suggestion(title: "Varrer a casa", frequency: .weekly),
        Suggestion(title: "Passear com o cachorro de manhã", frequency: .daily),
        Suggestion(title: "Passear com o cachorro à noite", frequency: .daily),
        Suggestion(title: "Limpar banheiro", frequency: .weekly),
        Suggestion(title: "Arrumar a cama", frequency: .daily),
        Suggestion(title: "Lavar roupas", frequency: .weekly),
    ]
}
