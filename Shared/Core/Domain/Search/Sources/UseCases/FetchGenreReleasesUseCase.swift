/// 세부장르의 발매를 가져온다(MAP-002-B).
@MainActor
public protocol FetchGenreReleasesUseCase: AnyObject {
    /// 같은 발매는 한 번만 넣는다. 무작위로 섞는 일(DIG-003-D)은 화면이 한다. 찾지 못했으면 비어 있다.
    func execute(genreName: String) async throws(MusicCatalogError) -> [CatalogAlbum]
}

@MainActor
public final class FetchGenreReleasesUseCaseImpl: FetchGenreReleasesUseCase {
    /// 발매가 이보다 적으면 곡으로도 찾아 채운다.
    static let sufficientReleaseCount = 20

    private let catalog: any GenreReleaseCatalog

    public init(catalog: any GenreReleaseCatalog) {
        self.catalog = catalog
    }

    /// 발매 이름만으로는 거의 나오지 않는 세부장르가 있다(#68). 모자라면 곡을 찾아 그 곡이 실린 발매를 뒤에 붙인다.
    public func execute(genreName: String) async throws(MusicCatalogError) -> [CatalogAlbum] {
        let albums = Self.removingDuplicates(try await catalog.albums(matchingGenre: genreName))
        guard albums.count < Self.sufficientReleaseCount else { return albums }
        let tracks: [CatalogTrack]
        do {
            tracks = try await catalog.tracks(matchingGenre: genreName)
        } catch {
            // 이미 찾은 발매가 있으면 그것만으로 넘겨 볼 수 있다.
            guard !albums.isEmpty else { throw error }
            return albums
        }
        return Self.removingDuplicates(albums + CatalogAlbum.releases(of: tracks))
    }

    /// 같은 발매는 처음 것만 남긴다. 커버 화면은 ID가 겹치는 목록을 그리지 못한다.
    private static func removingDuplicates(_ albums: [CatalogAlbum]) -> [CatalogAlbum] {
        var seen = Set<CatalogID>()
        return albums.filter { seen.insert($0.id).inserted }
    }
}
