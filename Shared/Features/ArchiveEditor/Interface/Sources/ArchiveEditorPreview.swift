/// 기록 시트의 30초 미리듣기 상태(COM-009).
public enum ArchiveEditorPreview: Equatable, Sendable {
    case idle
    /// iTunes에서 미리듣기 주소를 찾는 중.
    case loading
    /// 재생 중. `elapsed`는 지난 초.
    case playing(elapsed: Double)
}
