import MSDesignSystem
import SharedArchiveDomain
import SharedFeatureArchiveInterface
import SwiftUI

/// ① 아카이브 홈(screens.md). 기록 목록(캐러셀·리스트·앨범 벽), ＋ 버튼, 보기·필터 메뉴, 필터 시트.
public struct ArchiveScreenView: View {
    let model: ScreenModel<ArchiveViewState, ArchiveViewAction>
    @State private var isFilterSheetPresented = false
    @State private var centeredItemID: ArchiveItemID?
    @Environment(\.openURL) private var openURL

    /// 디깅 화면과 같은 배경 크로스페이드 시간.
    private static let backdropCrossfadeDuration: TimeInterval = 0.5

    private var isFilterActive: Bool {
        model.state?.filter.isActive ?? false
    }

    /// 고른 보기는 Shared가 저장하고 상태로 내려준다(ARC-021).
    private var displayMode: ArchiveDisplayMode {
        model.state?.displayMode ?? .carousel
    }

    public var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                ScreenHeader(title: "아카이브") {
                    crateButton
                    viewOptionsMenu
                    DSIconButton(.search, accessibilityLabel: "보관함 검색") { model.send(.searchTapped) }
                    DSIconButton(.folder, accessibilityLabel: "스마트 폴더") { model.send(.foldersTapped) }
                }
                if let state = model.state {
                    content(state)
                } else {
                    LoadingScreen()
                }
            }
            DSIconButton(.plus, kind: .floating, accessibilityLabel: "기록 추가") { model.send(.addTapped) }
                .padding(DSSpacing.lg)
        }
        .background { backdrop }
        .animation(.easeInOut(duration: Self.backdropCrossfadeDuration), value: centeredItemID)
        .onAppear { model.send(.appeared) }
        .sheet(isPresented: $isFilterSheetPresented) {
            if let state = model.state {
                ArchiveFilterSheet(filter: state.filter, genreIDs: state.genreIDs, tags: state.tags, checklist: state.checklist) {
                    model.send(.filterChanged($0))
                }
                    .presentationDetents([.medium, .large])
            }
        }
    }

    @ViewBuilder
    private func content(_ state: ArchiveViewState) -> some View {
        if state.items.isEmpty, !state.filter.isActive {
            DSEmptyState(
                icon: .note,
                title: ArchiveEmptyDisplay.title,
                message: ArchiveEmptyDisplay.message,
                actionTitle: ArchiveEmptyDisplay.actionTitle
            ) { model.send(.addTapped) }
            .frame(maxHeight: .infinity)
        } else if state.items.isEmpty {
            // 필터에 맞는 기록이 없으면 비워 둔다.
            Spacer()
        } else {
            items(state)
        }
    }

    @ViewBuilder
    private func items(_ state: ArchiveViewState) -> some View {
        let targets = Dictionary(uniqueKeysWithValues: state.items.map { ($0.id, $0.listenTarget) })
        let actions = ArchiveItemActions(
            select: { model.send(.itemTapped(id: $0)) },
            delete: { model.send(.deleteTapped(id: $0)) },
            listenTitle: MusicAppDisplay.listenTitle(state.musicApp),
            listenURL: { id in targets[id].flatMap { MusicAppDisplay.listenURL(state.musicApp, $0) } },
            otherListens: { id in targets[id].map { MusicAppDisplay.otherListenOptions(state.musicApp, $0) } ?? [] },
            open: { openURL($0) }
        )
        switch displayMode {
        case .carousel:
            ArchiveCarouselScreen(items: state.items, centeredID: $centeredItemID, actions: actions)
        case .grid:
            ArchiveGridView(items: state.items, actions: actions)
        case .list:
            List {
                ForEach(state.items) { item in
                    Button { model.send(.itemTapped(id: item.id)) } label: { ArchiveItemRow(item: item) }
                        .buttonStyle(DSPressStyle(.highlight))
                        .plainListRow()
                        .swipeActions {
                            Button("삭제", role: .destructive) { model.send(.deleteTapped(id: item.id)) }
                        }
                        .archiveItemMenu(item.id, actions)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    /// 담은 곡 수를 배지로 단다(DIG-004-J).
    private var crateButton: some View {
        let count = model.state?.crateCount ?? 0
        return DSIconButton(.crate, accessibilityLabel: CrateBadgeDisplay.accessibilityLabel(count)) { model.send(.crateTapped) }
            .overlay(alignment: .topTrailing) {
                if let text = CrateBadgeDisplay.text(count) {
                    Text(text)
                        .dsTypography(DSTypography.labelSm)
                        .foregroundStyle(DSColor.textOnAccent.color)
                        .padding(.horizontal, DSSpacing.xxs)
                        .frame(minWidth: Self.crateBadgeSide, minHeight: Self.crateBadgeSide)
                        .background(DSColor.accentPrimary.color, in: Capsule())
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
    }

    private static let crateBadgeSide: CGFloat = 18

    /// 보기 방식과 필터를 한 메뉴로 묶는다(#105). 필터가 켜져 있으면 아이콘 오른쪽 위에 점을 찍는다.
    private var viewOptionsMenu: some View {
        Menu {
            Picker("보기", selection: Binding(get: { displayMode }, set: { model.send(.displayModeChanged($0)) })) {
                ForEach(ArchiveDisplayMode.allCases, id: \.self) { mode in
                    Label(mode.title, systemImage: mode.systemImage).tag(mode)
                }
            }
            Divider()
            Button { isFilterSheetPresented = true } label: {
                Label(isFilterActive ? "필터 · 적용됨" : "필터", systemImage: (isFilterActive ? DSIcon.filterActive : DSIcon.filter).rawValue)
            }
        } label: {
            Image(systemName: displayMode.systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(DSColor.textPrimary.color)
                .frame(width: DSSize.touchTarget, height: DSSize.touchTarget)
                .dsGlassBackground()
                .overlay(alignment: .topTrailing) {
                    if isFilterActive {
                        Circle()
                            .fill(DSColor.accentTint.color)
                            .frame(width: Self.filterDotSide, height: Self.filterDotSide)
                    }
                }
        }
        .accessibilityLabel("보기 방식: \(displayMode.title)" + (isFilterActive ? ", 필터 적용됨" : ""))
    }

    private static let filterDotSide: CGFloat = 8

    /// 캐러셀이면 가운데 커버를 흐리게 깐다. 나머지·빈 화면은 기본 배경.
    @ViewBuilder
    private var backdrop: some View {
        if displayMode.usesArtworkBackdrop, let items = model.state?.items, !items.isEmpty {
            let centered = items.first { $0.id == centeredItemID } ?? items[0]
            DSBlurredBackdrop(.artwork(centered.artworkSource), style: .glass)
                .id(centered.id)
                .transition(.opacity)
        } else {
            DSColor.backgroundBase.color.ignoresSafeArea()
        }
    }
}

/// ①-1 필터 시트(ARC-009, ARC-017-C, ARC-022): 종류, 발매 형태(앨범일 때, OR), 세부장르, 태그(장르와 따로), 체크, 초기화. 형태 말고는 모두 AND.
struct ArchiveFilterSheet: View {
    let filter: ArchiveListFilter
    let genreIDs: [String]
    let tags: [String]
    let checklist: Checklist
    let onChange: (ArchiveListFilter) -> Void

    private static let genreChipMinWidth: CGFloat = 96

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                kindSection
                if filter.kind == .album { releaseTypeSection }
                if !genreIDs.isEmpty { genreSection }
                if !tags.isEmpty { tagSection }
                if !checklist.items.isEmpty { checkSection }
                DSButton("초기화", kind: .secondary) { onChange(ArchiveListFilter()) }
                    .disabled(!filter.isActive)
            }
            .padding(DSSpacing.lg)
        }
        .tint(DSColor.accentTint.color)
    }

    private var kindSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader("종류")
            Picker("종류", selection: Binding(get: { filter.kind }, set: { onChange(filter.with(kind: $0)) })) {
                ForEach(ArchiveFilter.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
        }
    }

    private var releaseTypeSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader("발매 형태")
            HStack(spacing: DSSpacing.xs) {
                ForEach(ReleaseType.allCases, id: \.self) { type in
                    Button { onChange(filter.togglingReleaseType(type)) } label: {
                        DSChip(type.title, kind: .filter(isSelected: filter.releaseTypes.contains(type)))
                    }
                    .buttonStyle(DSPressStyle())
                }
            }
        }
    }

    private var genreSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader("장르")
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: Self.genreChipMinWidth), spacing: DSSpacing.xs, alignment: .leading)],
                alignment: .leading,
                spacing: DSSpacing.xs
            ) {
                ForEach(genreIDs, id: \.self) { genreID in
                    Button { onChange(filter.togglingGenre(genreID)) } label: {
                        DSChip(genreID, kind: .filter(isSelected: filter.genreIDs.contains(genreID)))
                    }
                    .buttonStyle(DSPressStyle())
                }
            }
        }
    }

    private var tagSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader("태그")
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: Self.genreChipMinWidth), spacing: DSSpacing.xs, alignment: .leading)],
                alignment: .leading,
                spacing: DSSpacing.xs
            ) {
                ForEach(tags, id: \.self) { tag in
                    Button { onChange(filter.togglingTag(tag)) } label: {
                        DSChip(tag, kind: .filter(isSelected: filter.tags.contains(tag)))
                    }
                    .buttonStyle(DSPressStyle())
                }
            }
        }
    }

    /// 고른 체크가 모두 켜진 기록만 남긴다(ARC-022).
    private var checkSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader("체크")
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: Self.genreChipMinWidth), spacing: DSSpacing.xs, alignment: .leading)],
                alignment: .leading,
                spacing: DSSpacing.xs
            ) {
                ForEach(checklist.items) { item in
                    Button { onChange(filter.togglingCheck(item.id)) } label: {
                        DSChip(item.name, kind: .filter(isSelected: filter.checkIDs.contains(item.id)))
                    }
                    .buttonStyle(DSPressStyle())
                }
            }
        }
    }
}

/// 빈 보관함 글자(ARC-008).
enum ArchiveEmptyDisplay {
    static let title = "아직 남긴 기록이 없어요"
    static let message = "들은 곡이나 앨범을 검색해서 첫 기록을 남겨 보세요."
    static let actionTitle = "기록 추가"
}

/// 상단 크레이트 버튼의 곡 수 배지(DIG-004-J).
enum CrateBadgeDisplay {
    private static let maximumCount = 99

    /// 비어 있으면 배지를 달지 않는다.
    static func text(_ count: Int) -> String? {
        guard count > 0 else { return nil }
        return count > maximumCount ? "\(maximumCount)+" : "\(count)"
    }

    static func accessibilityLabel(_ count: Int) -> String {
        count > 0 ? "크레이트, 담은 곡 \(count)곡" : "크레이트"
    }
}
