/// 외부 카탈로그에서 곡과 앨범을 함께 찾는다(ARC-010).
@MainActor
public protocol SearchCatalogUseCase: AnyObject {
    /// 공백뿐인 검색어는 카탈로그를 부르지 않고 빈 결과를 돌려준다.
    func execute(query: String) async throws(MusicCatalogError) -> CatalogSearchResult
}
