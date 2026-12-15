import SharedArchiveDomain

/// 이름 입력 창. 추가와 이름 바꾸기가 같은 창을 쓴다.
public struct MyChecklistNameEditor: Equatable, Sendable {
    public enum Mode: Equatable, Sendable {
        case add
        case rename(ChecklistItemID)
    }

    public var mode: Mode
    public var text: String
    /// 저장을 막는 이유. nil이면 저장 버튼을 켠다.
    public var error: ChecklistError?

    public init(mode: Mode, text: String, error: ChecklistError?) {
        self.mode = mode
        self.text = text
        self.error = error
    }
}

public struct MyChecklistViewState: Equatable, Sendable {
    public var items: [ChecklistItem]
    public var nameEditor: MyChecklistNameEditor?
    /// 지우기 확인 창의 대상.
    public var deleteConfirmation: ChecklistItem?

    public init(
        items: [ChecklistItem] = [],
        nameEditor: MyChecklistNameEditor? = nil,
        deleteConfirmation: ChecklistItem? = nil
    ) {
        self.items = items
        self.nameEditor = nameEditor
        self.deleteConfirmation = deleteConfirmation
    }
}
