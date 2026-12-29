import KanaKanjiConverterModule
import SwiftUtils

public enum CandidateRanking {
    /// 先頭が入力の続きを補う予測なら、読みが完全に一致する最上位の候補だけを前に出す。
    public static func preferExactReading(_ target: String, in candidates: inout [Candidate]) {
        let count = target.count
        guard count > 0, let first = candidates.first, first.rubyCount > count else {
            return
        }
        let reading = target.toKatakana()
        guard first.data.map(\.ruby).joined().hasPrefix(reading),
              let index = candidates.firstIndex(where: {
                  $0.inputable && $0.rubyCount == count && $0.data.map(\.ruby).joined() == reading
              }) else {
            return
        }
        let exact = candidates.remove(at: index)
        candidates.insert(exact, at: 0)
    }
}
