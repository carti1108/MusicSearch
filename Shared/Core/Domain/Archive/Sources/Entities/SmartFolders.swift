/// 폴더 화면 탭별 최상위 폴더.
public struct SmartFolders: Equatable, Sendable {
    public let releaseYear: [FolderItem]
    public let listenYear: [FolderItem]
    public let genre: [FolderItem]
    public let rating: [FolderItem]

    public init(releaseYear: [FolderItem], listenYear: [FolderItem], genre: [FolderItem], rating: [FolderItem]) {
        self.releaseYear = releaseYear
        self.listenYear = listenYear
        self.genre = genre
        self.rating = rating
    }
}
