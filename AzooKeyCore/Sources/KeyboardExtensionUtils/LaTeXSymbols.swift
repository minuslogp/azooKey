import Foundation
import KanaKanjiConverterModule

public enum LaTeXSymbols {
    // 英語入力で初めて検索したときに一度だけ読み込む。
    private static let symbols: [String: [String]] = {
        guard let url = Bundle.module.url(forResource: "LaTeXSymbols", withExtension: "tsv"),
              let table = try? String(contentsOf: url, encoding: .utf8) else {
            return [:]
        }
        var result: [String: [String]] = [:]
        for line in table.split(separator: "\n") {
            let fields = line.split(separator: "\t", maxSplits: 1)
            if fields.count == 2 {
                result[String(fields[0]), default: []].append(String(fields[1]))
            }
        }
        return result
    }()

    public static func prependMatches(for input: ComposingText, to candidates: inout [Candidate]) {
        let command = input.convertTarget
        // Gamma と gamma のように大文字・小文字で異なる記号を優先する。
        guard !command.isEmpty, let matches = symbols[command] ?? symbols[command.lowercased()] else {
            return
        }
        let symbolCandidates = matches.map { symbol in
            Candidate(
                text: symbol, value: -1, composingCount: .inputCount(input.input.count), lastMid: MIDData.一般.mid,
                data: [DicdataElement(word: symbol, ruby: command, cid: CIDData.記号.cid, mid: MIDData.一般.mid, value: -1)],
                isLearningTarget: false
            )
        }
        candidates.removeAll { matches.contains($0.text) }
        candidates.insert(contentsOf: symbolCandidates, at: 0)
    }
}
