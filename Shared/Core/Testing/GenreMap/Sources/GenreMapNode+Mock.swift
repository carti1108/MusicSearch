import SharedGenreMapDomain

/// 화면 Example·테스트가 같이 쓰는 기본 장르 맵. `ArchiveItem.mocks`의 세부장르를 모두 담는다.
extension GenreMapNode {
    public static let mocks: [GenreMapNode] = [
        ("shoegaze", "Shoegaze", "rock"), ("dream-pop", "Dream Pop", "pop"), ("post-rock", "Post-Rock", "rock"),
        ("art-rock", "Art Rock", "rock"), ("slowcore", "Slowcore", "rock"), ("noise-pop", "Noise Pop", "pop"),
        ("ambient", "Ambient", "electronic"), ("trip-hop", "Trip-Hop", "electronic"), ("city-pop", "City Pop", "pop"),
        ("neo-soul", "Neo-Soul", "rnb"),
    ].map { id, name, category in
        GenreMapNode(id: id, displayName: name, categoryId: category, x: 0, y: 0, parentIds: [], neighborIds: [])
    }
}
