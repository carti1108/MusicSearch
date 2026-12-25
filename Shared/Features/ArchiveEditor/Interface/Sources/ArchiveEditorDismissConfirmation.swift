/// 바뀐 내용이 있을 때 기록 시트를 닫거나 디깅으로 넘어가기 전에 띄우는 확인 창(ARC-020, 문구는 ARC-014).
public struct ArchiveEditorDismissConfirmation: Equatable, Sendable {
    public static let message = "작성 중인 내용이 저장되지 않았어요."
    public static let saveTitle = "저장"
    public static let discardTitle = "변경 내용 버리기"
    public static let keepEditingTitle = "계속 편집"

    /// 저장 버튼이 켜진 상태일 때만 `저장`을 보인다.
    public var canSave: Bool
    /// `여기서 디깅`을 눌러 띄웠다. 저장하거나 버린 뒤 디깅을 시작한다.
    public var startsDigging: Bool

    public init(canSave: Bool, startsDigging: Bool = false) {
        self.canSave = canSave
        self.startsDigging = startsDigging
    }

    /// `저장`이 보낼 동작.
    public var saveAction: ArchiveEditorViewAction { startsDigging ? .digConfirmed(savesChanges: true) : .saveTapped }
    /// `변경 내용 버리기`가 보낼 동작.
    public var discardAction: ArchiveEditorViewAction { startsDigging ? .digConfirmed(savesChanges: false) : .discardConfirmed }
}
