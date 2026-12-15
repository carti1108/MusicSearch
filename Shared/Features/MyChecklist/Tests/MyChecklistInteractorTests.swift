import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureMyChecklist
import SharedFeatureMyChecklistInterface
import SharedFeatureMyChecklistTesting
import SharedPresentationTesting
import Testing

/// 내 체크리스트 화면(ARC-022).
@MainActor
final class MyChecklistInteractorTests {
    private let preference = StubChecklistPreference()
    private let views = FakeMyChecklistViewFactory()
    private let listener = FakeMyChecklistListener()
    private let parent = TestParentRouter()
    private var router: (any ViewableRouting)?

    private var view: FakeMyChecklistView { views.views[0] }
    private var state: MyChecklistViewState { view.state! }

    private func open() {
        let dependency = FakeMyChecklistDependency(
            fetchChecklistUseCase: FetchChecklistUseCaseImpl(preference: preference),
            saveChecklistUseCase: SaveChecklistUseCaseImpl(preference: preference),
            archiveItemIDGenerator: SequentialArchiveItemIDGenerator()
        )
        let router = MyChecklistBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
        parent.attach(router)
        self.router = router
        view.onAction?(.appeared)
    }

    private func send(_ action: MyChecklistViewAction) {
        view.onAction?(action)
    }

    @Test func 저장된목록이없을때_화면이나타나면_기본항목3개를그리는지() {
        // given / when
        open()

        // then
        #expect(state == MyChecklistViewState(items: Checklist.standard.items))
    }

    @Test func 추가를누르면_빈이름입력창을저장을막은채여는지() {
        // given
        open()

        // when
        send(.addTapped)

        // then
        #expect(state.nameEditor == MyChecklistNameEditor(mode: .add, text: "", error: .emptyName))
    }

    @Test func 추가창에서이름을입력하고_저장하면_맨뒤에붙이고기기에저장하는지() {
        // given
        open()
        send(.addTapped)
        send(.nameChanged(" 팝적인 사운드 "))

        // when
        send(.nameSubmitted)

        // then
        let added = ChecklistItem(id: ChecklistItemID("id-1"), name: "팝적인 사운드")
        #expect(state.items == Checklist.standard.items + [added])
        #expect(preference.storedChecklist?.items.last == added)
    }

    @Test func 새이름을추가하면_다음새줄입력을이어서여는지() {
        // given
        open()
        send(.addTapped)
        send(.nameChanged("팝적인 사운드"))

        // when
        send(.nameSubmitted)

        // then
        #expect(state.nameEditor == MyChecklistNameEditor(mode: .add, text: "", error: .emptyName))
    }

    @Test func 새줄이비어있을때_완료하면_추가하지않고새줄을닫는지() {
        // given
        open()
        send(.addTapped)

        // when
        send(.nameSubmitted)

        // then
        #expect(state == MyChecklistViewState(items: Checklist.standard.items))
        #expect(preference.storedChecklist == nil)
    }

    @Test func 이름을지웠을때_완료하면_원래이름그대로두고입력을닫는지() {
        // given
        open()
        send(.renameTapped(.intro))
        send(.nameChanged("  "))

        // when
        send(.nameSubmitted)

        // then
        #expect(state == MyChecklistViewState(items: Checklist.standard.items))
    }

    @Test func 맞는이름을쓰다가_다른곳을누르면_저장하고입력을닫는지() {
        // given
        open()
        send(.renameTapped(.untilEnd))
        send(.nameChanged("끝까지 좋음"))

        // when
        send(.nameEditingEnded)

        // then
        #expect(state.items.last == ChecklistItem(id: .untilEnd, name: "끝까지 좋음"))
        #expect(state.nameEditor == nil)
    }

    @Test func 중복이름을쓰다가_다른곳을누르면_저장하지않고입력을닫는지() {
        // given
        open()
        send(.addTapped)
        send(.nameChanged("인트로"))

        // when
        send(.nameEditingEnded)

        // then
        #expect(state == MyChecklistViewState(items: Checklist.standard.items))
    }

    @Test func 있는이름을입력하면_중복오류로저장을막는지() {
        // given
        open()
        send(.addTapped)

        // when
        send(.nameChanged("인 트로"))

        // then
        #expect(state.nameEditor?.error == .duplicateName)
    }

    @Test func 중복이름일때_저장을보내면_추가하지않고창을유지하는지() {
        // given
        open()
        send(.addTapped)
        send(.nameChanged("끝까지"))

        // when
        send(.nameSubmitted)

        // then
        #expect(state.items == Checklist.standard.items)
        #expect(state.nameEditor?.text == "끝까지")
        #expect(preference.storedChecklist == nil)
    }

    @Test func 이름바꾸기를누르면_지금이름을채운입력창을여는지() {
        // given
        open()

        // when
        send(.renameTapped(.intro))

        // then
        #expect(state.nameEditor == MyChecklistNameEditor(mode: .rename(.intro), text: "인트로", error: nil))
    }

    @Test func 이름바꾸기창에서_저장하면_ID는그대로이름만바꾸는지() {
        // given
        open()
        send(.renameTapped(.intro))
        send(.nameChanged("도입부"))

        // when
        send(.nameSubmitted)

        // then
        #expect(state.items.first == ChecklistItem(id: .intro, name: "도입부"))
        #expect(preference.storedChecklist?.items.first?.name == "도입부")
    }

    @Test func 입력창에서_취소하면_창을닫고목록은그대로인지() {
        // given
        open()
        send(.addTapped)
        send(.nameChanged("새 항목"))

        // when
        send(.nameEditingCancelled)

        // then
        #expect(state == MyChecklistViewState(items: Checklist.standard.items))
    }

    @Test func 항목을끌어옮기면_순서를바꿔저장하는지() {
        // given
        open()

        // when
        send(.moved(from: 2, to: 0))

        // then
        #expect(state.items.map(\.id) == [.untilEnd, .intro, .untilOneMinute])
        #expect(preference.storedChecklist?.items.map(\.id) == [.untilEnd, .intro, .untilOneMinute])
    }

    @Test func 지우기를누르면_지우지않고확인창을띄우는지() {
        // given
        open()

        // when
        send(.deleteTapped(.untilOneMinute))

        // then
        #expect(state.deleteConfirmation == ChecklistItem(id: .untilOneMinute, name: "1분까지"))
        #expect(state.items == Checklist.standard.items)
    }

    @Test func 확인창에서_지우기를누르면_항목을빼고저장하는지() {
        // given
        open()
        send(.deleteTapped(.untilOneMinute))

        // when
        send(.deleteConfirmed)

        // then
        #expect(state.items.map(\.id) == [.intro, .untilEnd])
        #expect(state.deleteConfirmation == nil)
        #expect(preference.storedChecklist?.items.map(\.id) == [.intro, .untilEnd])
    }

    @Test func 확인창에서_취소하면_항목이남는지() {
        // given
        open()
        send(.deleteTapped(.intro))

        // when
        send(.deleteCancelled)

        // then
        #expect(state == MyChecklistViewState(items: Checklist.standard.items))
    }

    @Test func 완료를누르면_리스너에닫힘을알리는지() {
        // given
        open()

        // when
        send(.closeTapped)

        // then
        #expect(listener.closeCount == 1)
    }
}
