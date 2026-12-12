/// 저장을 막은 이유.
public enum ArchiveSaveError: Error, Equatable, Sendable {
    /// 같은 기록이 이미 있다(ARC-003-C). 그 기록을 연다.
    case duplicate(ArchiveItem)
}
