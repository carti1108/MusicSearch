/// 바뀐 내용이 있을 때 기록 시트를 닫기 전에 띄우는 확인 창(ARC-020, 문구는 ARC-014).
public struct ArchiveEditorDismissConfirmation: Equatable, Sendable {
    public static let message = "작성 중인 내용이 저장되지 않았어요."
    public static let saveTitle = "저장"
    public static let discardTitle = "변경 내용 버리기"
    public static let keepEditingTitle = "계속 편집"

    /// 저장 버튼이 켜진 상태일 때만 `저장`을 보인다.
    public var canSave: Bool

    public init(canSave: Bool) {
        self.canSave = canSave
    }
}
