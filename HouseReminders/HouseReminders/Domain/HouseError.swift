//
//  HouseError.swift
//  HouseReminders
//

/// Why an action on the house failed, with the pt-BR text shown to the member (S02-R9.1).
nonisolated enum HouseError: Error, CaseIterable, Equatable, Sendable {
    case invalidCode
    case houseFull
    case alreadyTaken
    case notYours
    case offline
    case unknown

    var message: String {
        switch self {
        case .invalidCode: "Código não encontrado. Confira e tente de novo."
        case .houseFull: "Essa casa já tem 2 membros."
        case .alreadyTaken: "Essa tarefa já foi pega."
        case .notYours: "Essa tarefa está com outra pessoa."
        case .offline: "Sem conexão. Tente novamente quando estiver online."
        case .unknown: "Algo deu errado. Tente novamente."
        }
    }
}
