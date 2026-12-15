import RIBs
import SharedArchiveDomain
import SharedFeatureMyChecklistInterface

/// 내 체크리스트 추가·이름 바꾸기·순서·삭제(ARC-022). 바꿀 때마다 바로 기기에 저장한다.
final class MyChecklistInteractor: PresentableInteractor<any MyChecklistViewContract> {
    private let fetchChecklistUseCase: any FetchChecklistUseCase
    private let saveChecklistUseCase: any SaveChecklistUseCase
    private let idGenerator: any ArchiveItemIDGenerator
    private weak var listener: (any MyChecklistListener)?
    private var checklist = Checklist(items: [])
    private var viewState = MyChecklistViewState()

    init(presenter: any MyChecklistViewContract, dependency: any MyChecklistDependency, listener: any MyChecklistListener) {
        fetchChecklistUseCase = dependency.fetchChecklistUseCase
        saveChecklistUseCase = dependency.saveChecklistUseCase
        idGenerator = dependency.archiveItemIDGenerator
        self.listener = listener
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    override func willResignActive() {
        presenter.onAction = nil
    }

    private func handle(_ action: MyChecklistViewAction) {
        switch action {
        case .appeared:
            checklist = fetchChecklistUseCase.execute()
            render { $0.items = checklist.items }
        case .closeTapped:
            listener?.didCloseMyChecklist()
        case .addTapped:
            openNameEditor(.add, text: "")
        case .renameTapped(let id):
            guard let item = checklist.items.first(where: { $0.id == id }) else { return }
            openNameEditor(.rename(id), text: item.name)
        case .nameChanged(let text):
            guard let editor = viewState.nameEditor else { return }
            openNameEditor(editor.mode, text: text)
        case .nameSubmitted:
            submitName(continuesAdding: true)
        case .nameEditingEnded:
            submitName(continuesAdding: false)
        case .nameEditingCancelled:
            render { $0.nameEditor = nil }
        case .moved(let from, let to):
            save(checklist.moving(from: from, to: to))
        case .deleteTapped(let id):
            render { $0.deleteConfirmation = checklist.items.first { $0.id == id } }
        case .deleteConfirmed:
            guard let item = viewState.deleteConfirmation else { return }
            save(checklist.removing(item.id))
        case .deleteCancelled:
            render { $0.deleteConfirmation = nil }
        }
    }

    private func openNameEditor(_ mode: MyChecklistNameEditor.Mode, text: String) {
        let error = checklist.nameError(for: text, excluding: Self.editingID(mode))
        render { $0.nameEditor = MyChecklistNameEditor(mode: mode, text: text, error: error) }
    }

    /// 비어 있으면 아무것도 바꾸지 않고 닫는다. 키보드 완료(`continuesAdding`)는 막을 이유가 있으면 입력을 그대로 두고,
    /// 새 줄을 저장하면 다음 새 줄을 연다. 다른 곳을 누르면 막을 이유가 있을 때 버리고 닫는다.
    private func submitName(continuesAdding: Bool) {
        guard let editor = viewState.nameEditor else { return }
        if editor.error == .emptyName {
            render { $0.nameEditor = nil }
            return
        }
        let next: Checklist
        do {
            switch editor.mode {
            case .add:
                next = try checklist.adding(name: editor.text, id: ChecklistItemID(idGenerator.makeID().rawValue))
            case .rename(let id):
                next = try checklist.renaming(id, to: editor.text)
            }
        } catch {
            render { $0.nameEditor = continuesAdding ? $0.nameEditor : nil }
            return
        }
        save(next)
        if continuesAdding, editor.mode == .add { openNameEditor(.add, text: "") }
    }

    /// 저장하고 열린 창을 모두 닫는다.
    private func save(_ next: Checklist) {
        checklist = next
        saveChecklistUseCase.execute(next)
        render {
            $0.items = next.items
            $0.nameEditor = nil
            $0.deleteConfirmation = nil
        }
    }

    private func render(_ change: (inout MyChecklistViewState) -> Void) {
        change(&viewState)
        presenter.render(viewState)
    }

    private static func editingID(_ mode: MyChecklistNameEditor.Mode) -> ChecklistItemID? {
        if case .rename(let id) = mode { return id }
        return nil
    }
}
