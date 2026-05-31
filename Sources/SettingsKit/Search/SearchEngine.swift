import Foundation

/// A scored match produced by ``SKSearchEngine`` for a single catalog row.
public struct SKSearchResult: Identifiable, Hashable, Sendable {
    /// The catalog row that matched.
    public let row: SKSearchableRow

    /// The relevance score; higher is a better match.
    public let score: Int

    public var id: String { row.id }

    public init(row: SKSearchableRow, score: Int) {
        self.row = row
        self.score = score
    }
}

/// Pure, stateless text-scoring search engine over a supplied catalog.
///
/// Scoring is computed per query term against each row's title, subtitle,
/// and keyword blob, then summed across terms. Terms are combined with
/// **AND** semantics: every term must contribute a non-zero score for a
/// row to match at all — if any term scores zero, the whole row is dropped.
///
/// Per-term scoring tiers (the best applicable tier for each field wins):
/// - Title exact match: 200
/// - Title prefix match: 120
/// - Title whole-word match: 90
/// - Title substring match: 60
/// - Keyword-blob substring match: 50
/// - Subtitle substring match: 40
///
/// As a multi-term tie-breaker bonus, when there is more than one term and
/// the full query string appears contiguously in the title, +50 is added.
///
/// Results are sorted by descending score, with ties broken alphabetically
/// by title.
public enum SKSearchEngine {
    /// Returns the scored, ranked results for `rawQuery` against `catalog`.
    ///
    /// The query is trimmed, lowercased, and split on whitespace into terms.
    /// An empty query yields an empty result set.
    public static func results(for rawQuery: String, in catalog: [SKSearchableRow]) -> [SKSearchResult] {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return [] }
        let terms = query.split(whereSeparator: { $0.isWhitespace }).map(String.init).filter { !$0.isEmpty }
        var results: [SKSearchResult] = []
        for row in catalog {
            let score = score(row: row, terms: terms, query: query)
            if score > 0 { results.append(SKSearchResult(row: row, score: score)) }
        }
        results.sort { lhs, rhs in
            if lhs.score != rhs.score { return lhs.score > rhs.score }
            return lhs.row.title < rhs.row.title
        }
        return results
    }

    /// Scores a single row against all terms, applying AND-across-terms
    /// semantics (any zero-scoring term disqualifies the row).
    private static func score(row: SKSearchableRow, terms: [String], query: String) -> Int {
        let title = row.title.lowercased()
        let subtitle = row.subtitle?.lowercased() ?? ""
        let keywordBlob = row.keywords.map { $0.lowercased() }.joined(separator: " ")
        var total = 0
        for term in terms {
            var termScore = 0
            if title == term { termScore = max(termScore, 200) }
            else if title.hasPrefix(term) { termScore = max(termScore, 120) }
            else if containsWord(title, term) { termScore = max(termScore, 90) }
            else if title.contains(term) { termScore = max(termScore, 60) }
            if subtitle.contains(term) { termScore = max(termScore, 40) }
            if keywordBlob.contains(term) { termScore = max(termScore, 50) }
            if termScore == 0 { return 0 }  // AND across terms
            total += termScore
        }
        if terms.count > 1, title.contains(query) { total += 50 }
        return total
    }

    /// Whole-word boundary matcher: returns true only when `needle` appears
    /// in `haystack` flanked by non-alphanumeric boundaries (or string ends).
    private static func containsWord(_ haystack: String, _ needle: String) -> Bool {
        guard !needle.isEmpty else { return false }
        let h = Array(haystack); let n = Array(needle)
        guard n.count <= h.count else { return false }
        var i = 0
        while i <= h.count - n.count {
            var match = true
            for j in 0 ..< n.count where h[i + j] != n[j] { match = false; break }
            if match {
                let leftOK = i == 0 || !h[i - 1].isLetter && !h[i - 1].isNumber
                let rightEnd = i + n.count
                let rightOK = rightEnd == h.count || !h[rightEnd].isLetter && !h[rightEnd].isNumber
                if leftOK, rightOK { return true }
            }
            i += 1
        }
        return false
    }
}
