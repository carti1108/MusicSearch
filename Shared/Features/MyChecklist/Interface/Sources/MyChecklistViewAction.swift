import SharedArchiveDomain

public enum MyChecklistViewAction: Equatable, Sendable {
    case appeared
    case closeTapped
    /// 맨 아래 새 줄에 입력을 연다.
    case addTapped
    case renameTapped(ChecklistItemID)
    /// 입력 중인 줄의 글자.
    case nameChanged(String)
    /// 키보드 완료. 맞는 이름이면 저장하고, 새 줄이면 다음 새 줄을 이어서 연다. 비어 있으면 그냥 닫는다.
    case nameSubmitted
    /// 다른 곳을 눌러 입력이 끝났다. 맞는 이름이면 저장하고 아니면 버리고 닫는다.
    case nameEditingEnded
    case nameEditingCancelled
    /// 끌어서 순서를 바꾼다. `from` 자리의 항목을 빼서 `to` 자리에 넣는다.
    case moved(from: Int, to: Int)
    /// 지우기 확인 창을 띄운다.
    case deleteTapped(ChecklistItemID)
    case deleteConfirmed
    case deleteCancelled
}
