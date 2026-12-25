import MSDesignSystem
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveEditorInterface
import SwiftUI

/// ②-1 기록 시트(ARC-001~004, ARC-015, ARC-019, DIG-003-A, DIG-005-E, DIG-007). 입력값은 모두 Shared에 보내고, 다시 그려진 상태를 보인다.
public struct ArchiveEditorScreenView: View {
    let model: ScreenModel<ArchiveEditorViewState, ArchiveEditorViewAction>
    @Environment(\.openURL) private var openURL
    @State private var toast: DSToastItem?

    public var body: some View {
        NavigationStack {
            Group {
                if let state = model.state {
                    ScrollView {
                        form(state).padding(DSSpacing.md)
                    }
                    .scrollDismissesKeyboard(.interactively)
                } else {
                    LoadingScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DSColor.backgroundBase.color)
            .navigationTitle(model.state?.screenTitle ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .tint(DSColor.accentTint.color)
        // 검증을 통과해 저장을 시작하면 성공으로 알린다. 저장이 끝나면 시트가 바로 닫혀 끝난 시점은 화면이 모른다.
        .sensoryFeedback(.success, trigger: model.state?.isSaving ?? false) { old, new in !old && new }
        .onAppear { model.send(.appeared) }
        // 미리듣기가 없는 곡(COM-009-F)
        .sensoryFeedback(.warning, trigger: model.state?.previewUnavailableCount ?? 0)
        .onChange(of: model.state?.previewUnavailableCount ?? 0) { _, _ in
            toast = DSToastItem(message: ArchiveEditorViewState.previewUnavailableMessage)
        }
        .dsToast($toast)
        .alert(
            model.state?.alert?.title ?? "",
            isPresented: Binding(get: { model.state?.alert != nil }, set: { _ in }),
            presenting: model.state?.alert
        ) { alert in
            if let cancelTitle = alert.cancelTitle {
                Button(cancelTitle, role: .cancel) { model.send(.alertCancelled) }
            }
            Button(alert.confirmTitle) { model.send(.alertConfirmed) }
        } message: { alert in
            if !alert.message.isEmpty { Text(alert.message) }
        }
        .confirmationDialog(
            "",
            isPresented: Binding(
                get: { model.state?.dismissConfirmation != nil },
                set: { if !$0 { model.send(.dismissConfirmationCancelled) } }
            ),
            titleVisibility: .hidden,
            presenting: model.state?.dismissConfirmation
        ) { confirmation in
            dismissConfirmationButtons(confirmation)
        } message: { _ in
            Text(ArchiveEditorDismissConfirmation.message)
        }
    }

    /// 시스템 툴바의 닫기·저장. 저장 중에는 저장 자리에 진행 표시를 둔다.
    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarTitle(title: model.state?.screenTitle ?? "")
        ToolbarItem(placement: .cancellationAction) {
            Button { model.send(.closeTapped) } label: { DSIcon.close.image }
                .accessibilityLabel("닫기")
        }
        ToolbarItem(placement: .confirmationAction) {
            if model.state?.isSaving == true {
                ProgressView()
            } else {
                Button { model.send(.saveTapped) } label: { Text("저장").dsTypography(DSTypography.titleMd) }
                    .disabled(!(model.state?.isSaveEnabled ?? false))
            }
        }
    }

    /// 닫거나 디깅을 시작하기 전 확인 창(ARC-020). 저장은 저장 버튼이 켜졌을 때만 보인다.
    @ViewBuilder
    private func dismissConfirmationButtons(_ confirmation: ArchiveEditorDismissConfirmation) -> some View {
        if confirmation.canSave {
            Button(ArchiveEditorDismissConfirmation.saveTitle) { model.send(confirmation.saveAction) }
        }
        Button(ArchiveEditorDismissConfirmation.discardTitle, role: .destructive) { model.send(confirmation.discardAction) }
        Button(ArchiveEditorDismissConfirmation.keepEditingTitle, role: .cancel) { model.send(.dismissConfirmationCancelled) }
    }

    private static let headerArtworkSide: CGFloat = 160

    /// 30초 미리듣기(COM-009). 재생 중에는 정지 버튼과 진행 시간을 보인다.
    private func previewButton(_ display: ArchiveEditorPreviewDisplay) -> some View {
        VStack(spacing: DSSpacing.xxs) {
            DSButton(display.title, kind: .secondary) { model.send(.previewTapped) }
                .disabled(!display.isEnabled)
            if let time = display.timeText {
                Text(time)
                    .dsTypography(DSTypography.labelMd)
                    .foregroundStyle(DSColor.textSecondary.color)
                    .monospacedDigit()
            }
        }
    }

    /// 고른 앱 말고 다른 앱으로 여는 메뉴(ARC-023).
    @ViewBuilder
    private func otherListenMenu(_ options: [ListenOption]) -> some View {
        if !options.isEmpty {
            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option.title) { openURL(option.url) }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(DSColor.textPrimary.color)
                    .frame(width: Self.otherListenMenuSide, height: Self.otherListenMenuSide)
                    .overlay(RoundedRectangle(cornerRadius: DSRadius.md).stroke(DSColor.borderSubtle.color))
            }
            .accessibilityLabel(MusicAppDisplay.otherListenTitle)
        }
    }

    private static let otherListenMenuSide: CGFloat = 44

    private func form(_ state: ArchiveEditorViewState) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.lg) {
            if let artwork = state.draft.headerArtworkSource {
                DSArtwork(artwork, size: .large(Self.headerArtworkSide))
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
            }
            if let url = state.listenLink.flatMap({ URL(string: $0.url) }) {
                HStack(spacing: DSSpacing.sm) {
                    DSButton(MusicAppDisplay.listenTitle(state.musicApp), kind: .secondary) { openURL(url) }
                    otherListenMenu(MusicAppDisplay.otherListenOptions(state.musicApp, state.draft.listenTarget))
                }
            }
            if state.canPreview {
                previewButton(ArchiveEditorPreviewDisplay(state.preview))
            }
            if state.canDig {
                DSButton(ArchiveEditorDisplay.digTitle, kind: .secondary) { model.send(.digTapped) }
            }
            field("제목") {
                TextField("제목", text: binding(state.draft.title) { .titleChanged($0) })
                    .raisedInput()
            }
            field("아티스트") {
                TextField("아티스트", text: binding(state.draft.artist) { .artistChanged($0) })
                    .raisedInput()
            }
            genres(state)
            tags(state)
            field("평점 \(String(format: "%.1f", state.draft.rating))") {
                DSStarRating(rating: state.draft.rating) { model.send(.ratingChanged($0)) }
            }
            if !state.checklist.items.isEmpty {
                checks(state)
            }
            if state.draft.kind == .album {
                field("발매 형태") {
                    HStack(spacing: DSSpacing.xs) {
                        ForEach(ReleaseType.allCases, id: \.self) { type in
                            Button { model.send(.releaseTypeTapped(type)) } label: {
                                DSChip(type.title, kind: .filter(isSelected: state.draft.releaseType == type))
                            }
                            .buttonStyle(DSPressStyle())
                        }
                    }
                }
            }
            if !state.albumTrackTitles.isEmpty {
                field("하이라이트 수록곡") {
                    ForEach(state.albumTrackTitles, id: \.self) { title in
                        Toggle(title, isOn: Binding(
                            get: { state.draft.highlightTrackTitles.contains(title) },
                            set: { _ in model.send(.highlightToggled(title: title)) }
                        ))
                    }
                }
            }
            sampleSource(state.draft)
            if let path = state.draft.discoveryPath {
                field(DiscoveryPath.displayTitle) {
                    Text(path.displayText).accessibilityLabel(path.accessibilityText)
                }
            }
            field("들은 날") {
                DatePicker(
                    "들은 날",
                    selection: binding(state.draft.listenDate.date) { .listenDateChanged(Timestamp(date: $0)) },
                    displayedComponents: .date
                )
                .labelsHidden()
                .environment(\.locale, Locale(identifier: "ko_KR"))
            }
            field("메모 (\(state.draft.memo.count)/\(ArchiveItemDraft.memoLimit))") {
                TextEditor(text: binding(state.draft.memo) { .memoChanged($0) })
                    .frame(minHeight: 100)
                    .scrollContentBackground(.hidden)
                    .background(DSColor.surfaceRaised.color, in: RoundedRectangle(cornerRadius: DSRadius.md))
            }
            if state.canDelete {
                deleteButton(isConfirming: state.isDeleteConfirming)
                    .padding(.top, DSSpacing.lg)
            }
        }
        .dsTypography(DSTypography.bodyLg)
        .foregroundStyle(DSColor.textPrimary.color)
    }

    /// 수정 모드 맨 아래 빨간 글자 버튼(ARC-004). 확인 창은 이 버튼 옆에 뜬다.
    private func deleteButton(isConfirming: Bool) -> some View {
        Button(role: .destructive) { model.send(.deleteTapped) } label: {
            Text(ArchiveEditorDisplay.deleteTitle)
                .dsTypography(DSTypography.bodyLg)
                .foregroundStyle(DSColor.statusError.color)
                .frame(maxWidth: .infinity, minHeight: DSSize.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(DSPressStyle(.highlight))
        .confirmationDialog(
            "",
            isPresented: Binding(
                get: { isConfirming },
                set: { if !$0 { model.send(.deleteCancelled) } }
            ),
            titleVisibility: .hidden
        ) {
            Button(ArchiveEditorDisplay.deleteTitle, role: .destructive) {
                UINotificationFeedbackGenerator().notificationOccurred(.warning)
                model.send(.deleteConfirmed)
            }
            Button(ArchiveEditorDisplay.cancelTitle, role: .cancel) { model.send(.deleteCancelled) }
        } message: {
            Text(ArchiveEditorDisplay.deleteMessage)
        }
    }

    /// 선택된 세부장르 칩과 직접 추가(결정 3: 서버 제안은 미리 선택된 칩으로 들어온다).
    private func genres(_ state: ArchiveEditorViewState) -> some View {
        field("장르") {
            FlowChips(items: state.genres) { genre in
                DSChip(genre.displayName, kind: .input) { model.send(.genreRemoved(id: genre.id)) }
            }
            TextField("장르 추가", text: binding(state.genreQuery) { .genreQueryChanged($0) })
                .raisedInput()
            FlowChips(items: state.genreCandidates) { genre in
                Button { model.send(.genreAdded(id: genre.id)) } label: {
                    DSChip("+ \(genre.displayName)", kind: .filter(isSelected: false))
                }
                .buttonStyle(DSPressStyle())
            }
        }
    }

    /// 내 체크리스트(ARC-022). 누르면 켜고 다시 누르면 끈다. 장르·태그처럼 줄이 차면 다음 줄로 넘어간다.
    private func checks(_ state: ArchiveEditorViewState) -> some View {
        field("체크") {
            FlowChips(items: state.checklist.items) { item in
                let isOn = state.draft.checkIDs.contains(item.id)
                Button { model.send(.checkToggled(item.id)) } label: {
                    DSChip(item.name, kind: .filter(isSelected: isOn))
                }
                .buttonStyle(DSPressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    /// 자유 태그(ARC-017-A): 단 태그 칩, 입력칸(완료로 추가), 다른 기록에 쓴 태그 추천.
    private func tags(_ state: ArchiveEditorViewState) -> some View {
        field("태그") {
            FlowChips(items: state.draft.tags.map(TagChipItem.init)) { tag in
                DSChip(tag.name, kind: .input) { model.send(.tagRemoved(tag.name)) }
            }
            TextField("#태그 추가", text: binding(state.tagQuery) { .tagQueryChanged($0) })
                .raisedInput()
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit { model.send(.tagSubmitted) }
            FlowChips(items: state.tagSuggestions.map(TagChipItem.init)) { tag in
                Button { model.send(.tagAdded(tag.name)) } label: {
                    DSChip("+ \(tag.name)", kind: .filter(isSelected: false))
                }
                .buttonStyle(DSPressStyle())
                .accessibilityLabel("\(tag.name) 태그 달기")
            }
        }
    }

    /// 샘플 원곡(DIG-007). 선택 입력이라 비워 둘 수 있다.
    private func sampleSource(_ draft: ArchiveItemDraft) -> some View {
        field(ArchiveEditorDisplay.sampleSourceTitle) {
            TextField(
                ArchiveEditorDisplay.sampleArtistPlaceholder,
                text: binding(draft.sampleArtist) { .sampleArtistChanged($0) }
            )
            .raisedInput()
            .accessibilityLabel("\(ArchiveEditorDisplay.sampleSourceTitle) \(ArchiveEditorDisplay.sampleArtistPlaceholder)")
            TextField(
                ArchiveEditorDisplay.sampleTitlePlaceholder,
                text: binding(draft.sampleTitle) { .sampleTitleChanged($0) }
            )
            .raisedInput()
            .accessibilityLabel("\(ArchiveEditorDisplay.sampleSourceTitle) \(ArchiveEditorDisplay.sampleTitlePlaceholder)")
        }
    }

    private func field(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(label).dsTypography(DSTypography.labelMd).foregroundStyle(DSColor.textSecondary.color)
            content()
        }
    }

    private func binding<Value>(_ value: Value, _ action: @escaping (Value) -> ArchiveEditorViewAction) -> Binding<Value> {
        Binding(get: { value }, set: { model.send(action($0)) })
    }
}

/// 가로로 넘치면 줄을 바꾸는 칩 묶음.
/// 태그 문자열을 `FlowChips`에 넘기기 위한 감싸개.
struct TagChipItem: Identifiable {
    let name: String
    var id: String { name }
}

struct FlowChips<Item: Identifiable, Chip: View>: View {
    let items: [Item]
    @ViewBuilder let chip: (Item) -> Chip

    var body: some View {
        FlowLayout(spacing: DSSpacing.xs) {
            ForEach(items) { chip($0) }
        }
    }
}

private extension View {
    /// 편집 화면 입력칸. 메모 칸과 같은 올린 면.
    func raisedInput() -> some View {
        padding(.horizontal, DSSpacing.sm)
            .frame(minHeight: DSSize.touchTarget)
            .background(DSColor.surfaceRaised.color, in: RoundedRectangle(cornerRadius: DSRadius.md))
    }
}
