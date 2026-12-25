import MSDesignSystem
import SharedFeatureGenreMapInterface
import SwiftUI

/// 세부장르를 누르면 뜨는 하단 시트(MAP-001). 내 영역은 저장한 기록 목록(누르면 수정 화면),
/// 인접 미개척은 연결된 내 장르, 원거리는 가까운 장르. 어느 위계든 `여기서 디깅`으로 그 장르의 발매를 넘겨 본다(MAP-002).
struct GenreMapSheetView: View {
    let sheet: GenreMapSheet
    let send: (GenreMapViewAction) -> Void
    /// 내용이 헤더 밑으로 올라갔는지. 올라갔을 때만 헤더 배경을 흐리게 깐다.
    @State private var isScrolledUnderHeader = false

    /// 장르 이름과 위계, 디깅 버튼은 위에 고정하고, 그 아래 내용만 스크롤한다. 스크롤한 내용은 헤더 뒤로 흐릿하게 지나간다.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                switch sheet {
                case .mine(let mine): mineContent(mine)
                case .unexplored(let unexplored): unexploredContent(unexplored)
                case .distant(let distant): distantContent(distant)
                }
            }
            .padding([.horizontal, .bottom], DSSpacing.lg)
            .padding(.top, DSSpacing.sm)
        }
        .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y + $0.contentInsets.top > 0 } action: { _, isScrolled in
            isScrolledUnderHeader = isScrolled
        }
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .tint(DSColor.accentTint.color)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: DSSpacing.sm) {
            title(sheet.displayName, caption: caption)
                .frame(maxWidth: .infinity, alignment: .leading)
            DSButton(Self.digTitle) { send(.digTapped) }
                .fixedSize()
        }
        .padding([.horizontal, .top], DSSpacing.lg)
        .padding(.bottom, DSSpacing.sm)
        .background(alignment: .top) { headerBlur }
        .animation(.easeOut(duration: Self.headerFadeDuration), value: isScrolledUnderHeader)
    }

    private var caption: String {
        switch sheet {
        case .mine(let mine): mine.captionText
        case .unexplored(let unexplored): unexplored.captionText
        case .distant(let distant): distant.captionText
        }
    }

    private static let digTitle = "여기서 디깅"
    private static let headerFadeDuration = 0.15
    /// 흐림이 헤더 아래로 번져 사라지는 길이. 경계선이 생기지 않게 한다.
    private static let headerBlurFadeLength = DSSpacing.lg

    /// 헤더 뒤 흐림. 아래쪽으로 갈수록 옅어져 스크롤 내용과 선 없이 이어진다.
    private var headerBlur: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .padding(.bottom, -Self.headerBlurFadeLength)
            .mask {
                LinearGradient(
                    stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.6), .init(color: .clear, location: 1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .padding(.bottom, -Self.headerBlurFadeLength)
            }
            .opacity(isScrolledUnderHeader ? 1 : 0)
            .allowsHitTesting(false)
    }

    @ViewBuilder
    private func mineContent(_ mine: MineGenreSheet) -> some View {
        section("내 기록") {
            VStack(spacing: DSSpacing.xs) {
                ForEach(mine.items) { item in
                    Button { send(.archiveItemTapped(id: item.id)) } label: { ArchiveItemRow(item: item) }
                        .buttonStyle(DSPressStyle(.highlight))
                }
            }
        }
    }

    @ViewBuilder
    private func unexploredContent(_ unexplored: UnexploredGenreSheet) -> some View {
        if !unexplored.connectedGenreNames.isEmpty {
            section("연결된 내 장르") { chips(unexplored.connectedGenreNames) }
        }
    }

    @ViewBuilder
    private func distantContent(_ distant: DistantGenreSheet) -> some View {
        if !distant.nearbyGenreNames.isEmpty {
            section("가까운 장르") { chips(distant.nearbyGenreNames) }
        }
    }

    private func title(_ name: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text(name)
                .dsTypography(DSTypography.headlineMd)
                .foregroundStyle(DSColor.textPrimary.color)
                .accessibilityAddTraits(.isHeader)
            Text(caption)
                .dsTypography(DSTypography.labelMd)
                .foregroundStyle(DSColor.textSecondary.color)
        }
    }

    private func section(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(label)
                .dsTypography(DSTypography.labelMd)
                .foregroundStyle(DSColor.textSecondary.color)
            content()
        }
    }

    /// 칩이 많으면 옆으로 민다.
    private func chips(_ names: [String]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DSSpacing.xs) {
                ForEach(names, id: \.self) { DSChip($0, kind: .tag) }
            }
        }
    }
}
