import RIBs

/// 부모(Root)가 부르는 계약.
@MainActor
public protocol ArchiveFolderDetailRouting: ViewableRouting {
    /// 기록이 바뀌었을 때 폴더 내용을 다시 불러온다.
    func refresh()
}
