import CoreGraphics
import MSDesignSystem
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain

/// 지도 글자의 위계 단계(MAP-001). 내 영역은 기록 건수 1 / 2~4 / 5건 이상 세 단계다.
public enum GenreLabelStyle: Equatable, Sendable {
    case mineSmall
    case mineMedium
    case mineLarge
    case adjacent
    case distant

    private static let mediumMinimumCount = 2
    private static let largeMinimumCount = 5

    public init(tier: GenreTier) {
        switch tier {
        case .mine(let count) where count >= Self.largeMinimumCount: self = .mineLarge
        case .mine(let count) where count >= Self.mediumMinimumCount: self = .mineMedium
        case .mine: self = .mineSmall
        case .adjacentUnexplored: self = .adjacent
        case .distant: self = .distant
        }
    }

    /// 단계별 크기: 내 영역 17 / 24 / 42pt, 인접 16pt, 원거리 14pt.
    var typography: DSTypographyToken {
        switch self {
        case .mineSmall: DSTypography.titleMd
        case .mineMedium: DSTypography.headlineMd
        case .mineLarge: DSTypography.rankMd
        case .adjacent: DSTypography.bodyMd
        case .distant: DSTypography.bodySm
        }
    }

    var color: DSColorToken {
        switch self {
        case .mineSmall, .mineMedium, .mineLarge: DSColor.textPrimary
        case .adjacent: DSColor.textSecondary
        case .distant: DSColor.textDisabled
        }
    }
}

/// 세부장르 글자를 놓는 정사각 평면(MAP-001).
public enum GenreMapPlane {
    public static let side: CGFloat = 1600
    public static let minimumZoom: CGFloat = 0.4
    public static let maximumZoom: CGFloat = 3
    /// 평면 가장자리에서 글자 중심까지 비워 두는 거리.
    public static let edgeMargin: CGFloat = 80

    public static var center: CGPoint {
        CGPoint(x: side / 2, y: side / 2)
    }

    /// 서버 좌표를 x·y 각각 순위로 바꿔 평면 전체에 고르게 편 자리(장르 ID → 글자 중심).
    /// 좌우·위아래 순서는 지키고(위가 +y), 장르 덩어리 사이의 빈 공간은 없앤다. 같은 값은 같은 자리다.
    public static func spreadPositions(of genres: [ClassifiedGenre]) -> [String: CGPoint] {
        let xs = rankFractions(genres.map(\.node.x))
        let ys = rankFractions(genres.map(\.node.y))
        let span = side - edgeMargin * 2
        var positions: [String: CGPoint] = [:]
        for (index, genre) in genres.enumerated() {
            positions[genre.node.id] = CGPoint(x: edgeMargin + span * xs[index], y: edgeMargin + span * (1 - ys[index]))
        }
        return positions
    }

    /// 값마다 0~1 순위 비율. 같은 값은 순위 평균을 쓰고, 값이 하나면 0.5.
    private static func rankFractions(_ values: [Double]) -> [CGFloat] {
        guard values.count > 1 else { return values.map { _ in 0.5 } }
        let sorted = values.sorted()
        let last = CGFloat(values.count - 1)
        return values.map { value in
            let first = sorted.firstIndex(of: value) ?? 0
            let lastIndex = sorted.lastIndex(of: value) ?? first
            return CGFloat(first + lastIndex) / 2 / last
        }
    }
}

extension MineGenreSheet {
    public var captionText: String {
        "내 영역 · 기록 \(itemCount)곡"
    }
}

extension UnexploredGenreSheet {
    public var captionText: String {
        isAdjacent ? "인접 미개척" : "원거리"
    }
}
