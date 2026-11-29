//
//  ChoreTitleTests.swift
//  HouseRemindersTests
//

import Testing
@testable import HouseReminders

struct ChoreTitleTests {
    @Test(arguments: ["  Lavar a louça  ", "\n\tLavar a louça\n", "Lavar a louça"])
    func trimsSurroundingSpaces(_ raw: String) throws {
        #expect(try ChoreTitle(raw).text == "Lavar a louça")
    }

    @Test(arguments: ["a", "é", "🧹", "👨‍👩‍👧"])
    func acceptsFrom1To60VisibleCharacters(_ character: String) throws {
        #expect(try ChoreTitle(character).text.count == 1)
        #expect(try ChoreTitle(String(repeating: character, count: 60)).text.count == 60)
        #expect(throws: ChoreTitle.Invalid.tooLong) {
            try ChoreTitle(String(repeating: character, count: 61))
        }
    }

    @Test func measuresAfterTrimming() throws {
        let title = try ChoreTitle("  " + String(repeating: "a", count: 60) + "  ")
        #expect(title.text.count == 60)
    }

    @Test(arguments: ["", "   ", "\n\t", "\u{FEFF}", "\u{2060}", "\u{200D}", "\u{3164}", " \u{FEFF} \u{2060} ", "\u{0007}"])
    func rejectsTitlesThatLookBlank(_ raw: String) {
        #expect(throws: ChoreTitle.Invalid.empty) { try ChoreTitle(raw) }
    }

    /// Characters that show nothing, though Unicode counts them as regular ones.
    static let blankSymbols = ["\u{2800}", "\u{FFF9}", "\u{FFFA}", "\u{FFFB}", "\u{FFFC}", "\u{13441}", "\u{13442}", "\u{1D159}"]

    @Test(arguments: blankSymbols)
    func rejectsTitlesMadeOnlyOfBlankSymbols(_ symbol: String) {
        #expect(throws: ChoreTitle.Invalid.empty) { try ChoreTitle(symbol) }
        #expect(throws: ChoreTitle.Invalid.empty) { try ChoreTitle(" \(symbol) \u{200D}") }
    }

    @Test(arguments: blankSymbols)
    func acceptsBlankSymbolsNextToVisibleText(_ symbol: String) throws {
        #expect(try ChoreTitle("Varrer\(symbol)casa").text == "Varrer\(symbol)casa")
    }

    /// Neighbours of the blank symbols, which do show something.
    @Test(arguments: ["\u{2801}", "\u{FFFD}", "\u{13440}a", "\u{1D158}", ".", "-"])
    func acceptsVisibleSymbols(_ symbol: String) throws {
        #expect(try ChoreTitle(symbol).text == symbol)
    }

    @Test func equalTitlesAreAllowed() throws {
        #expect(try ChoreTitle("Varrer") == ChoreTitle(" Varrer "))
    }

    @Test func messages() {
        #expect(ChoreTitle.Invalid.empty.message == "Digite um nome para a tarefa.")
        #expect(ChoreTitle.Invalid.tooLong.message == "Use no máximo 60 caracteres.")
    }
}
