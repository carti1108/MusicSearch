/// 기록 화면 알럿. 입력 오류 문구는 ARC-001·ARC-014 그대로다.
public enum ArchiveEditorAlert: Equatable, Sendable {
    case genreRequired
    case memoTooLong
    case saveFailed

    public var title: String {
        switch self {
        case .genreRequired, .memoTooLong: "입력 오류"
        case .saveFailed: "저장 실패"
        }
    }

    public var message: String {
        switch self {
        case .genreRequired: "최소 1개의 장르를 입력해주세요."
        case .memoTooLong: "메모는 500자를 초과할 수 없습니다."
        case .saveFailed: "저장 중 문제가 발생했습니다."
        }
    }

    /// 확인 버튼 문구. 누르면 `alertConfirmed`를 보낸다.
    public var confirmTitle: String { "확인" }
}
