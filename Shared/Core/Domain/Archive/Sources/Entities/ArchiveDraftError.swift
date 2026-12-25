/// 기록 저장 전 검증 실패(ARC-001). 위에서부터 먼저 걸리는 것 하나만 알린다.
public enum ArchiveDraftError: Equatable, Sendable {
    case genreRequired
    case memoTooLong
    /// 샘플 원곡의 아티스트나 곡 제목이 100자를 넘었다(DIG-007-F).
    case sampleSourceTooLong
}
