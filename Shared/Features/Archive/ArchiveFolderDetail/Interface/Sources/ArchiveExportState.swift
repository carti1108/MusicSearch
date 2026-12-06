import SharedArchiveDomain

/// 내보내기 화면 상태(ARC-013). 진행 중에는 화면 터치를 막고 진행 건수를 보인다.
public enum ArchiveExportState: Equatable, Sendable {
    case idle
    case exporting(ExportProgress)
    case completed(successCount: Int, failedCount: Int)
}
