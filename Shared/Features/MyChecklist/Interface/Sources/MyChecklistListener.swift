@MainActor
public protocol MyChecklistListener: AnyObject {
    /// 완료 버튼이나 시트 쓸어내리기. 바꾼 내용은 이미 저장돼 있다.
    func didCloseMyChecklist()
}
