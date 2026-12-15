import MSDesignSystem
import SharedArchiveDomain
import SharedFeatureMyChecklistInterface
import SwiftUI

/// 설정 → 내 체크리스트 시트(ARC-022). 미리알림처럼 줄을 누르면 그 자리에서 고치고, 맨 아래 새 줄에 바로 쓴다.
/// 끌어서 순서를 바꾸고, 왼쪽으로 밀어 지운다(확인 창). 기록 시트처럼 카드 없이 배경 위에 라벨과 글자를 둔다.
public struct MyChecklistScreenView: View {
    let model: ScreenModel<MyChecklistViewState, MyChecklistViewAction>
    @FocusState private var isEditing: Bool
    /// 키보드 완료로 포커스가 풀린 것인지. 이때는 입력 끝으로 보지 않고, 이어지는 새 줄에 다시 포커스를 준다.
    @State private var isSubmitting = false

    public var body: some View {
        NavigationStack {
            Group {
                if let state = model.state {
                    list(state)
                } else {
                    LoadingScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DSColor.backgroundBase.color)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .tint(DSColor.accentTint.color)
        .onAppear { model.send(.appeared) }
        .onChange(of: model.state?.nameEditor?.mode) { _, mode in isEditing = mode != nil }
        .onChange(of: isEditing) { _, editing in
            guard !editing else { return }
            if isSubmitting {
                isSubmitting = false
                isEditing = model.state?.nameEditor != nil
                return
            }
            if model.state?.nameEditor != nil { model.send(.nameEditingEnded) }
        }
        .alert(
            model.state?.deleteConfirmation.map { MyChecklistDisplay.deleteMessage(name: $0.name) } ?? "",
            isPresented: Binding(get: { model.state?.deleteConfirmation != nil }, set: { _ in }),
            presenting: model.state?.deleteConfirmation
        ) { _ in
            Button(MyChecklistDisplay.deleteTitle, role: .destructive) { model.send(.deleteConfirmed) }
            Button(MyChecklistDisplay.cancelTitle, role: .cancel) { model.send(.deleteCancelled) }
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarTitle(title: MyChecklistDisplay.title)
        ToolbarItem(placement: .confirmationAction) {
            Button {
                if model.state?.nameEditor != nil { model.send(.nameEditingEnded) }
                model.send(.closeTapped)
            } label: {
                Text(MyChecklistDisplay.doneTitle).dsTypography(DSTypography.titleMd)
            }
        }
    }

    private func list(_ state: MyChecklistViewState) -> some View {
        List {
            sectionLabel(MyChecklistDisplay.itemsLabel)
            ForEach(state.items) { item in
                if case .rename(item.id) = state.nameEditor?.mode, let editor = state.nameEditor {
                    editingRow(editor, placeholder: item.name)
                } else {
                    row(item)
                }
            }
            .onMove { source, destination in
                guard let from = source.first else { return }
                // List는 원래 배열 기준으로 넣을 자리를 준다. 도메인은 옮긴 뒤 자리를 받는다.
                model.send(.moved(from: from, to: destination > from ? destination - 1 : destination))
            }
            if let editor = state.nameEditor, editor.mode == .add {
                editingRow(editor, placeholder: MyChecklistDisplay.newRowTitle)
            } else {
                newRow
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .environment(\.defaultMinListRowHeight, Self.rowHeight)
    }

    private static let rowHeight: CGFloat = 44

    /// 기록 시트의 칸 이름과 같은 모양.
    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .dsTypography(DSTypography.labelMd)
            .foregroundStyle(DSColor.textSecondary.color)
            .plainRow(top: DSSpacing.md)
            .moveDisabled(true)
    }

    private func row(_ item: ChecklistItem) -> some View {
        Text(item.name)
            .dsTypography(DSTypography.bodyLg)
            .foregroundStyle(DSColor.textPrimary.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture { model.send(.renameTapped(item.id)) }
            .plainRow()
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button(MyChecklistDisplay.deleteTitle, role: .destructive) { model.send(.deleteTapped(item.id)) }
            }
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("이름 고치기")
    }

    /// 입력 중인 줄. 키보드 완료는 저장(새 줄이면 다음 새 줄로), 다른 곳을 누르면 맞는 이름만 저장한다.
    private func editingRow(_ editor: MyChecklistNameEditor, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            TextField(placeholder, text: Binding(
                get: { model.state?.nameEditor?.text ?? "" },
                set: { model.send(.nameChanged($0)) }
            ))
            .dsTypography(DSTypography.bodyLg)
            .foregroundStyle(DSColor.textPrimary.color)
            .focused($isEditing)
            .submitLabel(.done)
            .onSubmit {
                isSubmitting = true
                model.send(.nameSubmitted)
            }
            if let message = MyChecklistDisplay.message(for: editor.error) {
                Text(message)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
            }
        }
        .plainRow()
        .moveDisabled(true)
    }

    private var newRow: some View {
        Text(MyChecklistDisplay.newRowTitle)
            .dsTypography(DSTypography.bodyLg)
            .foregroundStyle(DSColor.textDisabled.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture { model.send(.addTapped) }
            .plainRow()
            .moveDisabled(true)
            .accessibilityAddTraits(.isButton)
    }
}

private extension View {
    /// 카드·구분선 없이 배경 위에 놓는 줄. 좌우 여백은 기록 시트와 같다.
    func plainRow(top: CGFloat = DSSpacing.xs) -> some View {
        listRowInsets(EdgeInsets(top: top, leading: DSSpacing.md, bottom: DSSpacing.xs, trailing: DSSpacing.md))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}
