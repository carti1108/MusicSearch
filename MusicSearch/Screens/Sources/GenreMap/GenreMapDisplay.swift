import CoreGraphics
import Foundation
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

    /// 점 반지름(화면 pt). 확대해도 그대로다.
    var dotRadius: CGFloat {
        switch self {
        case .mineLarge: 8
        case .mineMedium: 6
        case .mineSmall: 4.5
        case .adjacent: 3
        case .distant: 1.5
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

/// 세부장르 점과 글자를 놓는 정사각 평면(MAP-001).
public enum GenreMapPlane {
    public static let side: CGFloat = 2600
    public static let minimumZoom: CGFloat = 0.2
    public static let maximumZoom: CGFloat = 8
    /// 평면 가장자리에서 점까지 비워 두는 거리. 덩어리 바깥으로 밀어 볼 빈 곳을 남긴다(MAP-001).
    public static let edgeMargin: CGFloat = 580
    /// 점 대신 이름을 그리기 시작하는 배율(MAP-001).
    public static let nameMinimumZoom: CGFloat = 2
    /// 대분류 이름이 사라지는 배율(MAP-001).
    public static let categoryNameMaximumZoom: CGFloat = 1.5
    /// 탭한 곳에서 장르를 고르는 반경, 화면 pt(MAP-001).
    public static let tapRadius: CGFloat = 22

    public static var center: CGPoint {
        CGPoint(x: side / 2, y: side / 2)
    }

    /// 서버 좌표(-1~1)를 비율 그대로 평면 자리로 바꾼다. 위가 +y다.
    public static func position(x: Double, y: Double) -> CGPoint {
        let span = side - edgeMargin * 2
        return CGPoint(x: edgeMargin + span * CGFloat(x + 1) / 2, y: edgeMargin + span * CGFloat(1 - y) / 2)
    }

    /// 이 배율부터 점 없이 이름만 그린다.
    public static func showsNames(zoom: CGFloat) -> Bool {
        zoom >= nameMinimumZoom
    }

    public static func showsCategoryNames(zoom: CGFloat) -> Bool {
        zoom < categoryNameMaximumZoom
    }
}

/// 탭한 곳에서 장르 고르기(MAP-001).
enum GenreMapHitTest {
    /// `radius` 안에서 가장 가까운 점의 id. 없으면 nil. 거리가 같으면 앞의 것.
    static func nearest(to point: CGPoint, in points: [(id: String, point: CGPoint)], radius: CGFloat) -> String? {
        var best: (id: String, distance: CGFloat)?
        for candidate in points {
            let distance = hypot(candidate.point.x - point.x, candidate.point.y - point.y)
            guard distance <= radius, distance < (best?.distance ?? .infinity) else { continue }
            best = (candidate.id, distance)
        }
        return best?.id
    }
}

/// 겹친 이름 중 남길 순서(MAP-001). 내 영역(기록 많은 순) > 인접 미개척 > 원거리, 같으면 지도 순서.
enum GenreLabelPriority {
    static func ordered(_ genres: [ClassifiedGenre]) -> [ClassifiedGenre] {
        genres.enumerated()
            .sorted { lhs, rhs in
                let (left, right) = (rank(lhs.element.tier), rank(rhs.element.tier))
                return left != right ? left < right : lhs.offset < rhs.offset
            }
            .map(\.element)
    }

    /// 작을수록 먼저. 내 영역은 기록이 많을수록 앞선다.
    private static func rank(_ tier: GenreTier) -> Int {
        switch tier {
        case .mine(let count): -count
        case .adjacentUnexplored: 1
        case .distant: 2
        }
    }
}

/// 이름 고르기(MAP-001). 앞에서부터 이미 자리 잡은 글자와 겹치지 않는 이름만 남긴다.
enum GenreLabelCulling {
    static func visible(_ candidates: [(id: String, frame: CGRect)], avoiding occupied: [CGRect]) -> [String] {
        var taken = occupied
        var shown: [String] = []
        for candidate in candidates where !taken.contains(where: { $0.intersects(candidate.frame) }) {
            taken.append(candidate.frame)
            shown.append(candidate.id)
        }
        return shown
    }
}

/// 대분류 이름이 자리 잡는 순서(MAP-001). 하위 장르가 많은 대분류부터, 같으면 지도 순서다.
enum GenreCategoryOrder {
    static func byMemberCount(_ centers: [GenreCategoryCenter], memberCategoryIDs: [String]) -> [GenreCategoryCenter] {
        let counts = memberCategoryIDs.reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
        return centers.enumerated()
            .sorted { lhs, rhs in
                let (left, right) = (counts[lhs.element.categoryID, default: 0], counts[rhs.element.categoryID, default: 0])
                return left != right ? left > right : lhs.offset < rhs.offset
            }
            .map(\.element)
    }
}

extension MineGenreSheet {
    public var captionText: String {
        "기록 \(itemCount)곡"
    }
}

extension UnexploredGenreSheet {
    public var captionText: String {
        "인접 미개척"
    }
}

extension DistantGenreSheet {
    public var captionText: String {
        "미개척"
    }
}

/// 지도 화면 글자. 풀스크린 캔버스라 제목 대신 왼쪽 위 상태 배지만 둔다(#105).
enum GenreMapDisplay {
    static func statusText(genres: [ClassifiedGenre]) -> String {
        let mine = genres.filter { if case .mine = $0.tier { true } else { false } }.count
        return "내 장르 \(mine) / \(genres.count)"
    }
}
