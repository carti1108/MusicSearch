/// 폴더 화면 탭별 최상위 폴더.
public struct SmartFolders: Equatable, Sendable {
    public let releaseYear: [FolderItem]
    public let listenYear: [FolderItem]
    public let genre: [FolderItem]
    public let rating: [FolderItem]
    /// 태그 폴더(ARC-017-D). 많이 쓴 순, 같으면 이름순.
    public let tag: [FolderItem]

    public init(releaseYear: [FolderItem], listenYear: [FolderItem], genre: [FolderItem], rating: [FolderItem], tag: [FolderItem] = []) {
        self.releaseYear = releaseYear
        self.listenYear = listenYear
        self.genre = genre
        self.rating = rating
        self.tag = tag
    }
}
