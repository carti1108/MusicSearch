import MSDesignSystem
import SharedArchiveDomain

/// 보기 메뉴 문구·아이콘(ARC-021).
extension ArchiveDisplayMode {
    public var title: String {
        switch self {
        case .carousel: "캐러셀"
        case .list: "리스트"
        case .grid: "앨범 벽"
        }
    }

    var systemImage: String {
        switch self {
        case .carousel: DSIcon.carousel.rawValue
        case .list: DSIcon.list.rawValue
        case .grid: "square.grid.3x3"
        }
    }

    /// 가운데 커버를 흐린 배경으로 까는 보기.
    var usesArtworkBackdrop: Bool {
        self == .carousel
    }
}
