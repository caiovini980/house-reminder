//
//  ChoreTitle.swift
//  HouseReminders
//

import Foundation

/// A chore's title: trimmed, visible and at most 60 characters (S02-R4).
nonisolated struct ChoreTitle: Equatable, Sendable {
    static let maxLength = 60

    enum Invalid: Error, Equatable, Sendable {
        case empty
        case tooLong

        var message: String {
            switch self {
            case .empty: "Digite um nome para a tarefa."
            case .tooLong: "Use no máximo 60 caracteres."
            }
        }
    }

    let text: String

    init(_ raw: String) throws(Invalid) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !Self.looksBlank(trimmed) else { throw .empty }
        guard trimmed.count <= Self.maxLength else { throw .tooLong }
        text = trimmed
    }

    /// Characters that show nothing, though Unicode counts them as regular ones (design §4).
    private static let blankSymbols: Set<Unicode.Scalar> = [
        "\u{2800}", // Braille blank
        "\u{FFF9}", "\u{FFFA}", "\u{FFFB}", // interlinear annotation marks
        "\u{FFFC}", // object replacement character
        "\u{13441}", "\u{13442}", // Egyptian hieroglyph blanks
        "\u{1D159}", // null notehead
    ]

    /// Trimming alone would accept a title made only of invisible characters.
    private static func looksBlank(_ text: String) -> Bool {
        text.unicodeScalars.allSatisfy {
            $0.properties.isWhitespace
                || $0.properties.generalCategory == .control
                || $0.properties.isDefaultIgnorableCodePoint
                || blankSymbols.contains($0)
        }
    }
}
