import KanaKanjiConverterModule
import KeyboardExtensionUtils
import XCTest

final class CandidateRankingTests: XCTestCase {
    private func candidate(_ text: String, _ readings: String...) -> Candidate {
        Candidate(
            text: text, value: -1, composingCount: .inputCount(3), lastMid: MIDData.一般.mid,
            data: readings.map { DicdataElement(ruby: $0, cid: CIDData.一般名詞.cid, mid: MIDData.一般.mid, value: -1) }
        )
    }

    func testExactReadingPrecedesLongerPredictions() {
        var japanese = [
            candidate("最後の", "サイゴ", "ノ"), candidate("最後に", "サイゴ", "ニ"),
            candidate("最後", "サイゴ"), candidate("最期", "サイゴ"),
        ]
        CandidateRanking.preferExactReading("さいご", in: &japanese)
        XCTAssertEqual(japanese.map(\.text), ["最後", "最後の", "最後に", "最期"])

        var brand = [
            candidate("Microsoft Word", "マイクロソフトワード"),
            candidate("Microsoft Office", "マイクロソフトオフィス"),
            candidate("Microsoft", "マイクロソフト"),
        ]
        CandidateRanking.preferExactReading("まいくろそふと", in: &brand)
        XCTAssertEqual(brand.map(\.text), ["Microsoft", "Microsoft Word", "Microsoft Office"])
    }

    func testMatchesAllClausesAndPreservesPredictionsWithoutAnExactMatch() {
        var results = [candidate("最後に", "サイゴニ"), candidate("背後", "ハイゴ"), candidate("最後", "サイ", "ゴ")]
        let original = results
        CandidateRanking.preferExactReading("さい", in: &results)
        XCTAssertEqual(results, original)
        CandidateRanking.preferExactReading("サイゴ", in: &results)
        XCTAssertEqual(results, [original[2], original[0], original[1]])
    }
}
