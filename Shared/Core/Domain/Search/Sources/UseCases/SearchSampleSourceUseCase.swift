import SharedArchiveDomain

/// 사용자가 적은 샘플 원곡(DIG-007)을 카탈로그에서 찾는다(DIG-003-C).
@MainActor
public protocol SearchSampleSourceUseCase: AnyObject {
    /// 곡 검색 결과를 출처가 준 순서 그대로 돌려준다. 어느 곡이 원곡인지는 사용자가 듣고 가린다.
    func execute(_ source: SampleSource) async throws(MusicCatalogError) -> [CatalogTrack]
}

@MainActor
public final class SearchSampleSourceUseCaseImpl: SearchSampleSourceUseCase {
    private let catalog: any MusicCatalog

    public init(catalog: any MusicCatalog) {
        self.catalog = catalog
    }

    /// 한 칸만 적었으면 적은 칸만으로 찾는다(DIG-007-F).
    public func execute(_ source: SampleSource) async throws(MusicCatalogError) -> [CatalogTrack] {
        let query = [source.title, source.artist].filter { !$0.isEmpty }.joined(separator: " ")
        return try await catalog.searchTracks(matching: query)
    }
}
