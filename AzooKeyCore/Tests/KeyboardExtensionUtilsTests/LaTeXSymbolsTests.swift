import KanaKanjiConverterModule
import KeyboardExtensionUtils
import XCTest

final class LaTeXSymbolsTests: XCTestCase {
    private func matches(_ command: String, existing: [Candidate] = []) -> [Candidate] {
        var input = ComposingText()
        input.insertAtCursorPosition(command, inputStyle: .direct)
        var candidates = existing
        LaTeXSymbols.prependMatches(for: input, to: &candidates)
        return candidates
    }

    func testCommandsAndCase() {
        for (command, symbol) in [
            ("infty", "∞"), ("Infty", "∞"), ("propto", "∝"), ("sum", "∑"),
            ("Gamma", "Γ"), ("gamma", "γ"), ("rightarrow", "→"), ("npreceq", "⪯̸"),
        ] {
            XCTAssertEqual(matches(command).first?.text, symbol, command)
        }
        XCTAssertTrue(matches("inft").isEmpty)
        XCTAssertTrue(matches("inftyx").isEmpty)
    }

    func testSymbolsComeFirstWithoutDuplicatesOrLearning() throws {
        let literal = Candidate(text: "infty", value: 0, composingCount: .inputCount(5), lastMid: MIDData.一般.mid, data: [])
        let duplicate = try XCTUnwrap(matches("infty").first)
        let results = matches("infty", existing: [literal, duplicate])
        XCTAssertEqual(results.map(\.text), ["∞", "infty"])
        XCTAssertFalse(results[0].isLearningTarget)
        XCTAssertEqual(results[0].data.first?.ruby, "infty")
        XCTAssertEqual(results[1], literal)
    }

    func testCompletionOnlyConsumesThePrefixToTheCursor() throws {
        var input = ComposingText()
        input.insertAtCursorPosition("inftyabc", inputStyle: .direct)
        _ = input.moveCursorFromCursorPosition(count: -3)
        var candidates: [Candidate] = []
        LaTeXSymbols.prependMatches(for: input.prefixToCursorPosition(), to: &candidates)
        input.prefixComplete(composingCount: try XCTUnwrap(candidates.first).composingCount)
        XCTAssertEqual(input.convertTarget, "abc")
    }
}
