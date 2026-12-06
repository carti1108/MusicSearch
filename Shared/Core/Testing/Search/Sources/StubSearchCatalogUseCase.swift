import SharedSearchDomain

/// 정해 둔 결과를 돌려주고 받은 검색어를 기록하는 유스케이스 대역.
@MainActor
public final class StubSearchCatalogUseCase: SearchCatalogUseCase {
    public var result: Result<CatalogSearchResult, MusicCatalogError>
    public private(set) var queries: [String] = []

    public init(result: Result<CatalogSearchResult, MusicCatalogError> = .success(CatalogSearchResult())) {
        self.result = result
    }

    public func execute(query: String) async throws(MusicCatalogError) -> CatalogSearchResult {
        queries.append(query)
        return try result.get()
    }
}
