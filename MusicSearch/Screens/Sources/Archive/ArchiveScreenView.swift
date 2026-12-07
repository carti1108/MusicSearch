import MSDesignSystem
import SharedArchiveDomain
import SharedFeatureArchiveInterface
import SwiftUI

/// ① 아카이브 홈(screens.md). 대시보드, 종류·세부장르 칩, 기록 목록, ＋ 버튼, 필터 시트.
public struct ArchiveScreenView: View {
    let model: ScreenModel<ArchiveViewState, ArchiveViewAction>
    @State private var isFilterSheetPresented = false

    public var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                ScreenHeader(title: "아카이브") {
                    DSIconButton(.search, accessibilityLabel: "보관함 검색") { model.send(.searchTapped) }
                    DSIconButton(.filter, accessibilityLabel: "필터") { isFilterSheetPresented = true }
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
        .background(DSColor.backgroundBase.color)
        .onAppear { model.send(.appeared) }
        .sheet(isPresented: $isFilterSheetPresented) {
            if let state = model.state {
                ArchiveFilterSheet(filter: state.filter) { model.send(.filterChanged($0)) }
                    .presentationDetents([.height(300)])
            }
        }
    }

    @ViewBuilder
    private func content(_ state: ArchiveViewState) -> some View {
        dashboard(state)
        chips(state)
        if state.totalCount == 0 {
            DSEmptyState(
                icon: .note, title: "아직 기록이 없어요", message: "좋아하는 곡·앨범을 검색해 첫 기록을 남겨 보세요.",
                actionTitle: "첫 기록 추가하기"
            ) { model.send(.addTapped) }
            .frame(maxHeight: .infinity)
        } else {
            List {
                ForEach(state.items) { item in
                    Button { model.send(.itemTapped(id: item.id)) } label: { ArchiveItemRow(item: item) }
                        .buttonStyle(.plain)
                        .listRowBackground(Color.clear)
                        .swipeActions {
                            Button("삭제", role: .destructive) { model.send(.deleteTapped(id: item.id)) }
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func dashboard(_ state: ArchiveViewState) -> some View {
        HStack(spacing: DSSpacing.sm) {
            dashboardCard(label: "총 기록", value: "\(state.totalCount)곡")
            dashboardCard(label: "가장 많은 장르", value: state.topGenreName)
        }
        .padding(.horizontal, DSSpacing.md)
    }

    private func dashboardCard(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text(label).dsTypography(DSTypography.labelMd).foregroundStyle(DSColor.textSecondary.color)
            Text(value).dsTypography(DSTypography.titleMd).foregroundStyle(DSColor.textPrimary.color).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DSSpacing.md)
        .background(DSColor.surfaceRaised.color, in: RoundedRectangle(cornerRadius: DSRadius.lg))
    }

    /// 종류 칩과 세부장르 칩(결정 5: 자유 태그는 섞지 않음).
    private func chips(_ state: ArchiveViewState) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DSSpacing.xs) {
                ForEach(ArchiveFilter.allCases, id: \.self) { kind in
                    Button { model.send(.filterChanged(state.filter.with(kind: kind))) } label: {
                        DSChip(kind.title, kind: .filter(isSelected: state.filter.kind == kind))
                    }
                }
                ForEach(state.genreIDs, id: \.self) { genreID in
                    Button { model.send(.filterChanged(state.filter.togglingGenre(genreID))) } label: {
                        DSChip(genreID, kind: .filter(isSelected: state.filter.genreIDs.contains(genreID)))
                    }
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, DSSpacing.md)
            .padding(.vertical, DSSpacing.sm)
        }
    }
}

/// ①-1 필터 시트(ARC-009): 곡 전개 평가 토글 3개.
struct ArchiveFilterSheet: View {
    let filter: ArchiveListFilter
    let onChange: (ArchiveListFilter) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader("곡 전개 평가")
            ForEach(ProgressionPart.allCases, id: \.self) { part in
                Toggle(part.title, isOn: Binding(
                    get: { filter.requires(part) },
                    set: { onChange(filter.with(progression: part, isOn: $0)) }
                ))
                .foregroundStyle(DSColor.textPrimary.color)
            }
            Spacer()
        }
        .padding(DSSpacing.lg)
        .tint(DSColor.accentTint.color)
    }
}
