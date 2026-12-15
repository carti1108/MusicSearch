import SharedArchiveDomain

/// 내 체크리스트 화면 글자(ARC-022).
enum MyChecklistDisplay {
    static let title = "내 체크리스트"
    static let doneTitle = "완료"
    static let itemsLabel = "체크 항목"
    static let newRowTitle = "체크 추가"
    static let cancelTitle = "취소"
    static let deleteTitle = "지우기"

    static func deleteMessage(name: String) -> String {
        "'\(name)' 체크를 지우면 모든 기록에서 이 체크가 사라져요"
    }

    /// 입력 중인 줄 아래 안내. 빈 이름은 저장하지 않고 닫기만 해서 문구를 두지 않는다.
    static func message(for error: ChecklistError?) -> String? {
        switch error {
        case .duplicateName: "이미 있는 이름이에요"
        case .nameTooLong: "\(Checklist.nameLimit)자까지 쓸 수 있어요"
        case .emptyName, nil: nil
        }
    }
}
