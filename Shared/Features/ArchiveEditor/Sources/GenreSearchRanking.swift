import SharedGenreMapDomain

/// 기록 시트 장르 검색의 후보와 순서(ARC-015).
///
/// 대소문자와 공백·`-`·`_`·`'`를 무시하고 비교한다. 순서는 이름이 같음 → 이름이 검색어로 시작 →
/// 이름 속 낱말이 검색어로 시작 → 그 밖에 포함이고, 같은 단계에서는 짧은 이름, 그다음 알파벳순이다.
enum GenreSearchRanking {
    private static let separators: Set<Character> = [" ", "-", "_", "'"]

    static func candidates(for query: String, in nodes: [GenreMapNode], excluding selected: Set<String>) -> [GenreMapNode] {
        let needle = normalized(query)
        guard !needle.isEmpty else { return [] }
        return nodes
            .filter { !selected.contains($0.id) }
            .compactMap { node in rank(of: node.displayName, needle: needle).map { (node, $0, normalized(node.displayName)) } }
            .sorted { lhs, rhs in
                if lhs.1 != rhs.1 { return lhs.1 < rhs.1 }
                if lhs.2.count != rhs.2.count { return lhs.2.count < rhs.2.count }
                return lhs.0.displayName.lowercased() < rhs.0.displayName.lowercased()
            }
            .map(\.0)
    }

    /// 0이 가장 앞. 검색어가 들어 있지 않으면 nil.
    private static func rank(of name: String, needle: String) -> Int? {
        let key = normalized(name)
        if key == needle { return 0 }
        if key.hasPrefix(needle) { return 1 }
        let words = name.lowercased().split(whereSeparator: { separators.contains($0) })
        let startsAWord = words.indices.dropFirst().contains { words[$0...].joined().hasPrefix(needle) }
        if startsAWord { return 2 }
        return key.contains(needle) ? 3 : nil
    }

    private static func normalized(_ text: String) -> String {
        text.lowercased().filter { !$0.isWhitespace && !separators.contains($0) }
    }
}
