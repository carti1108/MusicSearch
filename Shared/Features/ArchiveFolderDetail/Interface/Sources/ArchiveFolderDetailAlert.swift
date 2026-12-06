/// 폴더 상세 알럿. 문구는 ARC-014 표준 문구 그대로다.
public enum ArchiveFolderDetailAlert: Equatable, Sendable {
    case musicAccountRequired
    case exportCompleted(successCount: Int, failedCount: Int)

    public var title: String {
        switch self {
        case .musicAccountRequired: "Spotify 연동 필요"
        case .exportCompleted: "내보내기 완료"
        }
    }

    public var message: String {
        switch self {
        case .musicAccountRequired: "플레이리스트를 내보내려면 Spotify 로그인이 필요합니다."
        case let .exportCompleted(success, failed): "성공: \(success)곡, 실패: \(failed)곡"
        }
    }

    /// 확인 버튼 문구. 누르면 `alertConfirmed`를 보낸다.
    public var confirmTitle: String {
        switch self {
        case .musicAccountRequired: "로그인"
        case .exportCompleted: "확인"
        }
    }

    /// 취소 버튼 문구. 없으면 nil. 누르면 `alertCancelled`를 보낸다.
    public var cancelTitle: String? {
        switch self {
        case .musicAccountRequired: "취소"
        case .exportCompleted: nil
        }
    }
}
