import SharedArchiveDomain

/// 기록 화면 알럿. 입력 오류 문구는 ARC-001·ARC-014·DIG-007-F, 중복 안내는 ARC-003-C 그대로다.
public enum ArchiveEditorAlert: Equatable, Sendable {
    case genreRequired
    case memoTooLong
    case sampleSourceTooLong
    case saveFailed
    case deleteFailed
    /// 같은 기록이 이미 있다. 확인을 누르면 그 기록을 연다.
    case duplicate(ArchiveItem)

    public var title: String {
        switch self {
        case .genreRequired, .memoTooLong, .sampleSourceTooLong: "입력 오류"
        case .saveFailed: "저장 실패"
        case .deleteFailed: "삭제 실패"
        case .duplicate: "이미 아카이브에 있어요"
        }
    }

    public var message: String {
        switch self {
        case .genreRequired: "최소 1개의 장르를 입력해주세요."
        case .memoTooLong: "메모는 500자를 초과할 수 없습니다."
        case .sampleSourceTooLong: "샘플 원곡의 아티스트와 곡 제목은 각각 100자를 초과할 수 없습니다."
        case .saveFailed: "저장 중 문제가 발생했습니다."
        case .deleteFailed: "삭제 중 문제가 발생했습니다."
        case .duplicate: ""
        }
    }

    /// 확인 버튼 문구. 누르면 `alertConfirmed`를 보낸다.
    public var confirmTitle: String {
        if case .duplicate = self { "기존 기록 열기" } else { "확인" }
    }

    /// 취소 버튼 문구. 있으면 누를 때 `alertCancelled`를 보낸다.
    public var cancelTitle: String? {
        if case .duplicate = self { "취소" } else { nil }
    }
}
