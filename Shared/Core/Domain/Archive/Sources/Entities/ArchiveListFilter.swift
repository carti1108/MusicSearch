/// 아카이브 메인 목록 필터. 종류(ARC-019), 장르 교집합(ARC-009), 태그 교집합(ARC-017-C), 곡 전개 평가를 함께 적용한다.
public struct ArchiveListFilter: Equatable, Sendable {
    public let kind: ArchiveFilter
    /// 고른 장르를 모두 가진 항목만 남긴다(AND).
    public let genreIDs: Set<String>
    /// 고른 태그를 대소문자 없이 모두 가진 항목만 남긴다(AND).
    public let tags: Set<String>
    public let requiresIntroGood: Bool
    public let requiresGoodUntilMiddle: Bool
    public let requiresGoodUntilEnd: Bool

    public init(
        kind: ArchiveFilter = .all,
        genreIDs: Set<String> = [],
        tags: Set<String> = [],
        requiresIntroGood: Bool = false,
        requiresGoodUntilMiddle: Bool = false,
        requiresGoodUntilEnd: Bool = false
    ) {
        self.kind = kind
        self.genreIDs = genreIDs
        self.tags = tags
        self.requiresIntroGood = requiresIntroGood
        self.requiresGoodUntilMiddle = requiresGoodUntilMiddle
        self.requiresGoodUntilEnd = requiresGoodUntilEnd
    }

    public var isActive: Bool { self != ArchiveListFilter() }

    /// 장르를 고르거나, 이미 골랐으면 뺀 새 필터.
    public func togglingGenre(_ genreID: String) -> ArchiveListFilter {
        ArchiveListFilter(
            kind: kind,
            genreIDs: genreIDs.symmetricDifference([genreID]),
            tags: tags,
            requiresIntroGood: requiresIntroGood,
            requiresGoodUntilMiddle: requiresGoodUntilMiddle,
            requiresGoodUntilEnd: requiresGoodUntilEnd
        )
    }

    /// 태그를 고르거나, 이미 골랐으면 뺀 새 필터.
    public func togglingTag(_ tag: String) -> ArchiveListFilter {
        ArchiveListFilter(
            kind: kind,
            genreIDs: genreIDs,
            tags: tags.symmetricDifference([tag]),
            requiresIntroGood: requiresIntroGood,
            requiresGoodUntilMiddle: requiresGoodUntilMiddle,
            requiresGoodUntilEnd: requiresGoodUntilEnd
        )
    }

    public func matches(_ item: ArchiveItem) -> Bool {
        kind.matches(item)
            && genreIDs.allSatisfy(item.genreIDs.contains)
            && tags.allSatisfy { tag in item.tags.contains { ArchiveTag.isSame($0, tag) } }
            && (!requiresIntroGood || item.progression.isIntroGood)
            && (!requiresGoodUntilMiddle || item.progression.isGoodUntilMiddle)
            && (!requiresGoodUntilEnd || item.progression.isGoodUntilEnd)
    }

    public func apply(to items: [ArchiveItem]) -> [ArchiveItem] {
        items.filter(matches)
    }
}
