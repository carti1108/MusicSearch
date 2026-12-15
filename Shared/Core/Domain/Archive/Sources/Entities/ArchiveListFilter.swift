/// 아카이브 메인 목록 필터. 종류(ARC-019), 발매 형태 합집합(ARC-009), 장르 교집합(ARC-009), 태그 교집합(ARC-017-C), 곡 전개 평가를 함께 적용한다.
public struct ArchiveListFilter: Equatable, Sendable {
    public let kind: ArchiveFilter
    /// 종류가 앨범일 때만 쓴다. 고른 형태 중 하나라도 맞는 앨범만 남긴다(OR).
    public let releaseTypes: Set<ReleaseType>
    /// 고른 장르를 모두 가진 항목만 남긴다(AND).
    public let genreIDs: Set<String>
    /// 고른 태그를 대소문자 없이 모두 가진 항목만 남긴다(AND).
    public let tags: Set<String>
    public let requiresIntroGood: Bool
    public let requiresGoodUntilMiddle: Bool
    public let requiresGoodUntilEnd: Bool

    public init(
        kind: ArchiveFilter = .all,
        releaseTypes: Set<ReleaseType> = [],
        genreIDs: Set<String> = [],
        tags: Set<String> = [],
        requiresIntroGood: Bool = false,
        requiresGoodUntilMiddle: Bool = false,
        requiresGoodUntilEnd: Bool = false
    ) {
        self.kind = kind
        self.releaseTypes = releaseTypes
        self.genreIDs = genreIDs
        self.tags = tags
        self.requiresIntroGood = requiresIntroGood
        self.requiresGoodUntilMiddle = requiresGoodUntilMiddle
        self.requiresGoodUntilEnd = requiresGoodUntilEnd
    }

    public var isActive: Bool { self != ArchiveListFilter() }

    /// 종류를 바꾼 새 필터. 앨범이 아니면 고른 형태를 비운다(ARC-009).
    public func selectingKind(_ kind: ArchiveFilter) -> ArchiveListFilter {
        copy(kind: kind, releaseTypes: kind == .album ? releaseTypes : [])
    }

    /// 발매 형태를 고르거나, 이미 골랐으면 뺀 새 필터.
    public func togglingReleaseType(_ type: ReleaseType) -> ArchiveListFilter {
        copy(releaseTypes: releaseTypes.symmetricDifference([type]))
    }

    /// 장르를 고르거나, 이미 골랐으면 뺀 새 필터.
    public func togglingGenre(_ genreID: String) -> ArchiveListFilter {
        copy(genreIDs: genreIDs.symmetricDifference([genreID]))
    }

    /// 태그를 고르거나, 이미 골랐으면 뺀 새 필터.
    public func togglingTag(_ tag: String) -> ArchiveListFilter {
        copy(tags: tags.symmetricDifference([tag]))
    }

    /// 곡 전개 평가 조건을 바꾼 새 필터.
    public func requiring(introGood: Bool? = nil, goodUntilMiddle: Bool? = nil, goodUntilEnd: Bool? = nil) -> ArchiveListFilter {
        ArchiveListFilter(
            kind: kind, releaseTypes: releaseTypes, genreIDs: genreIDs, tags: tags,
            requiresIntroGood: introGood ?? requiresIntroGood,
            requiresGoodUntilMiddle: goodUntilMiddle ?? requiresGoodUntilMiddle,
            requiresGoodUntilEnd: goodUntilEnd ?? requiresGoodUntilEnd
        )
    }

    public func matches(_ item: ArchiveItem) -> Bool {
        kind.matches(item)
            && (releaseTypes.isEmpty || item.releaseType.map(releaseTypes.contains) == true)
            && genreIDs.allSatisfy(item.genreIDs.contains)
            && tags.allSatisfy { tag in item.tags.contains { ArchiveTag.isSame($0, tag) } }
            && (!requiresIntroGood || item.progression.isIntroGood)
            && (!requiresGoodUntilMiddle || item.progression.isGoodUntilMiddle)
            && (!requiresGoodUntilEnd || item.progression.isGoodUntilEnd)
    }

    public func apply(to items: [ArchiveItem]) -> [ArchiveItem] {
        items.filter(matches)
    }

    private func copy(
        kind: ArchiveFilter? = nil,
        releaseTypes: Set<ReleaseType>? = nil,
        genreIDs: Set<String>? = nil,
        tags: Set<String>? = nil
    ) -> ArchiveListFilter {
        ArchiveListFilter(
            kind: kind ?? self.kind,
            releaseTypes: releaseTypes ?? self.releaseTypes,
            genreIDs: genreIDs ?? self.genreIDs,
            tags: tags ?? self.tags,
            requiresIntroGood: requiresIntroGood,
            requiresGoodUntilMiddle: requiresGoodUntilMiddle,
            requiresGoodUntilEnd: requiresGoodUntilEnd
        )
    }
}
