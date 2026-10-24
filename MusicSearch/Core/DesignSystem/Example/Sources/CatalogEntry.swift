import SwiftUI

/// 카탈로그 목록. 컴포넌트 16종은 명세 문서 이름과 같다.
enum CatalogEntry: String, CaseIterable, Identifiable {
    case artwork = "Artwork"
    case blurredBackdrop = "BlurredBackdrop"
    case button = "Button"
    case chip = "Chip"
    case emptyState = "EmptyState"
    case glassContainer = "GlassContainer"
    case loadingIndicator = "LoadingIndicator"
    case podiumCard = "PodiumCard"
    case rankBadge = "RankBadge"
    case searchField = "SearchField"
    case sectionHeader = "SectionHeader"
    case segmentedControl = "SegmentedControl"
    case toast = "Toast"
    case trackCard = "TrackCard"
    case trackRow = "TrackRow"
    case trendIndicator = "TrendIndicator"
    case coverFlow = "CoverFlow"
    case uikitHosting = "UIKitHosting"

    var id: String { rawValue }

    @MainActor @ViewBuilder
    var page: some View {
        switch self {
        case .artwork: ArtworkPage()
        case .blurredBackdrop: BlurredBackdropPage()
        case .button: ButtonPage()
        case .chip: ChipPage()
        case .emptyState: EmptyStatePage()
        case .glassContainer: GlassContainerPage()
        case .loadingIndicator: LoadingIndicatorPage()
        case .podiumCard: PodiumCardPage()
        case .rankBadge: RankBadgePage()
        case .searchField: SearchFieldPage()
        case .sectionHeader: SectionHeaderPage()
        case .segmentedControl: SegmentedControlPage()
        case .toast: ToastPage()
        case .trackCard: TrackCardPage()
        case .trackRow: TrackRowPage()
        case .trendIndicator: TrendIndicatorPage()
        case .coverFlow: CoverFlowPage()
        case .uikitHosting: UIKitHostingPage()
        }
    }
}
