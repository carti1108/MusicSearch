import SharedArchiveDomain

/// 지도 노드를 아카이브 기준으로 내 영역·인접 미탐색·원거리로 나눈다(MAP-001).
public protocol ClassifyGenreMapUseCase: Sendable {
    func execute(nodes: [GenreMapNode], items: [ArchiveItem]) -> GenreMapTiers
}
