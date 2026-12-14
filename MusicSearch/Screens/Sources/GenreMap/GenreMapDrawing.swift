import MSDesignSystem
import SharedGenreMapDomain
import UIKit

/// 지금 보이는 배율과 위치. 화면 좌표 = 평면 좌표 × 배율 − 위치.
struct GenreMapViewport: Equatable {
    var zoom: CGFloat = 1
    var offset: CGPoint = .zero

    func screen(_ point: CGPoint) -> CGPoint {
        CGPoint(x: point.x * zoom - offset.x, y: point.y * zoom - offset.y)
    }

    /// 화면 `bounds`에 드는 평면 영역.
    func planeRect(for bounds: CGRect) -> CGRect {
        CGRect(x: (bounds.minX + offset.x) / zoom, y: (bounds.minY + offset.y) / zoom, width: bounds.width / zoom, height: bounds.height / zoom)
    }
}

/// 지도 한 장을 그릴 준비를 마친 내용(MAP-001). 평면 좌표와 글자 모양을 한 번만 계산해 둔다.
@MainActor
final class GenreMapScene {
    struct Genre {
        let id: String
        let point: CGPoint
        let tier: GenreTier
        let style: GenreLabelStyle
        /// 화면에서 늘 같은 크기로 그리는 이름.
        let name: NSAttributedString
        let nameSize: CGSize
        let accessibilityLabel: String
        let accessibilityValue: String
    }

    struct Line {
        let from: CGPoint
        let to: CGPoint
        let isHighlighted: Bool
    }

    /// 대분류 이름은 장르 글자 아래에 깔리도록 더 연하게 그린다.
    static let categoryAlpha: CGFloat = 0.55

    /// 지도 순서.
    let genres: [Genre]
    /// 겹친 이름을 남길 순서(MAP-001).
    let namePriority: [Genre]
    let lines: [Line]
    /// 장르가 많은 대분류부터.
    let categories: [(text: NSAttributedString, point: CGPoint)]
    let selectedGenreID: String?
    /// 내 영역·인접 미개척 장르. 접근성 요소를 만든다.
    let accessibleGenres: [Genre]
    private let byID: [String: Genre]

    init(content: GenreMapContent, traits: UITraitCollection) {
        let built = content.genres.map { Self.genre($0, traits: traits) }
        let byID = Dictionary(built.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        self.byID = byID
        genres = built
        namePriority = GenreLabelPriority.ordered(content.genres).compactMap { byID[$0.node.id] }
        accessibleGenres = content.genres.filter { $0.tier != .distant }.compactMap { byID[$0.node.id] }
        selectedGenreID = content.selectedGenreID
        lines = content.connections.compactMap { connection in
            guard let from = byID[connection.fromID]?.point, let to = byID[connection.toID]?.point else { return nil }
            let selected = content.selectedGenreID
            return Line(from: from, to: to, isHighlighted: selected == connection.fromID || selected == connection.toID)
        }
        let categoryFont = DSTypography.headlineMd.uiFont(compatibleWith: traits)
        let ordered = GenreCategoryOrder.byMemberCount(content.categoryCenters, memberCategoryIDs: content.genres.map(\.node.categoryId))
        categories = ordered.map { center in
            let text = NSAttributedString(string: GenreCategoryName.displayName(for: center.categoryID), attributes: [
                .font: categoryFont,
                .foregroundColor: DSColor.textDisabled.uiColor.withAlphaComponent(Self.categoryAlpha),
            ])
            return (text, GenreMapPlane.position(x: center.x, y: center.y))
        }
    }

    func genre(_ id: String) -> Genre? {
        byID[id]
    }

    func position(of genreID: String) -> CGPoint? {
        byID[genreID]?.point
    }

    private static func genre(_ genre: ClassifiedGenre, traits: UITraitCollection) -> Genre {
        let style = GenreLabelStyle(tier: genre.tier)
        let name = NSAttributedString(string: genre.node.displayName, attributes: [
            .font: style.typography.uiFont(compatibleWith: traits),
            .foregroundColor: GenreMapPalette.color(for: genre.tier),
        ])
        return Genre(
            id: genre.node.id,
            point: GenreMapPlane.position(x: genre.node.x, y: genre.node.y),
            tier: genre.tier,
            style: style,
            name: name,
            nameSize: name.size(),
            accessibilityLabel: genre.node.displayName,
            accessibilityValue: genre.tier.accessibilityText
        )
    }
}

/// 보이는 부분을 한 번에 그리는 그림판(MAP-001, ADR-0024). 2배 미만은 점만, 2배 이상은 점 없이 이름만 제자리에 그린다.
/// 터치는 아래 스크롤 뷰가 받는다.
final class GenreMapDrawingView: UIView {
    var scene: GenreMapScene? {
        didSet {
            rebuildAccessibility()
            setNeedsDisplay()
        }
    }

    var viewport = GenreMapViewport() {
        didSet {
            guard viewport != oldValue else { return }
            updateAccessibilityFrames()
            setNeedsDisplay()
        }
    }

    var onActivate: ((String) -> Void)?
    /// 마지막으로 그린 이름 자리(화면 좌표). 탭할 때 쓴다.
    private var drawnNameFrames: [(id: String, frame: CGRect)] = []
    private var genreElements: [GenreMapAccessibilityElement] = []

    /// 고른 장르 테두리의 여백과 굵기.
    private static let selectionPadding = CGSize(width: 10, height: 4)
    private static let selectionLineWidth: CGFloat = 1.5
    /// 화면 가장자리에 걸친 글자도 그리려고 넓혀 보는 거리(화면 pt).
    private static let visibleMargin: CGFloat = 120

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        backgroundColor = .clear
        isUserInteractionEnabled = false
        contentMode = .redraw
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        guard let scene, let context = UIGraphicsGetCurrentContext() else { return }
        let margin = Self.visibleMargin / viewport.zoom
        let visible = viewport.planeRect(for: bounds).insetBy(dx: -margin, dy: -margin)
        if GenreMapPlane.showsCategoryNames(zoom: viewport.zoom) {
            drawCategories(scene)
        }
        drawLines(scene, in: context)
        if GenreMapPlane.showsNames(zoom: viewport.zoom) {
            drawnNameFrames = drawNames(scene, visible: visible, in: context)
        } else {
            drawnNameFrames = []
            drawDots(scene, visible: visible, in: context)
        }
    }

    /// 화면 좌표 `point`에 있는 장르. 이름을 그리는 배율이면 그 이름, 아니면 반경 안에서 가장 가까운 점.
    func genreID(at point: CGPoint) -> String? {
        guard let scene else { return nil }
        if GenreMapPlane.showsNames(zoom: viewport.zoom) {
            return drawnNameFrames.first { $0.frame.contains(point) }?.id
        }
        let points = scene.genres.map { (id: $0.id, point: viewport.screen($0.point)) }
        return GenreMapHitTest.nearest(to: point, in: points, radius: GenreMapPlane.tapRadius)
    }

    /// 장르가 많은 대분류부터 그리고, 앞서 그린 대분류 이름과 겹치는 이름은 숨긴다.
    private func drawCategories(_ scene: GenreMapScene) {
        let frames = scene.categories.enumerated().map { index, category -> (id: String, frame: CGRect) in
            (String(index), centered(category.text.size(), at: viewport.screen(category.point)))
        }
        for id in GenreLabelCulling.visible(frames, avoiding: []) {
            guard let index = Int(id) else { continue }
            scene.categories[index].text.draw(in: frames[index].frame)
        }
    }

    private func drawLines(_ scene: GenreMapScene, in context: CGContext) {
        for highlighted in [false, true] {
            let path = CGMutablePath()
            for line in scene.lines where line.isHighlighted == highlighted {
                path.move(to: viewport.screen(line.from))
                path.addLine(to: viewport.screen(line.to))
            }
            let color = highlighted ? GenreMapPalette.highlightedLine : GenreMapPalette.line
            context.addPath(path)
            context.setStrokeColor(color.cgColor)
            context.setLineWidth(highlighted ? 1.5 : 1)
            context.strokePath()
        }
    }

    /// 원거리부터 그려 내 영역 점이 위에 오게 한다. 고른 장르 점은 테두리로 감싼다.
    private func drawDots(_ scene: GenreMapScene, visible: CGRect, in context: CGContext) {
        let shown = scene.namePriority.reversed().filter { visible.contains($0.point) }
        if traitCollection.userInterfaceStyle == .dark {
            drawHalos(shown, in: context)
        }
        for genre in shown {
            let center = viewport.screen(genre.point)
            let radius = genre.style.dotRadius
            context.setFillColor(GenreMapPalette.color(for: genre.tier).cgColor)
            context.fillEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            if genre.id == scene.selectedGenreID {
                let ring = radius + Self.selectionPadding.height
                context.setStrokeColor(DSColor.textPrimary.uiColor.cgColor)
                context.setLineWidth(Self.selectionLineWidth)
                context.strokeEllipse(in: CGRect(x: center.x - ring, y: center.y - ring, width: ring * 2, height: ring * 2))
            }
        }
    }

    /// 다크 모드에서 내 영역·인접 점 둘레에 아주 약한 빛을 번지게 한다(MAP-001).
    private func drawHalos(_ genres: [GenreMapScene.Genre], in context: CGContext) {
        let base = GenreMapPalette.haloColor
        for genre in genres {
            guard let halo = GenreMapPalette.halo(for: genre.tier) else { continue }
            let colors = [base.withAlphaComponent(halo.alpha).cgColor, base.withAlphaComponent(0).cgColor] as CFArray
            guard let gradient = CGGradient(colorsSpace: nil, colors: colors, locations: [0, 1]) else { continue }
            let center = viewport.screen(genre.point)
            let radius = genre.style.dotRadius
            context.drawRadialGradient(
                gradient, startCenter: center, startRadius: radius, endCenter: center, endRadius: radius * halo.radiusScale, options: []
            )
        }
    }

    /// 보이는 이름을 제자리에 그린다. 겹치면 위계 순서로 남기고 나머지는 숨긴다(MAP-001). 그린 자리를 돌려준다.
    private func drawNames(_ scene: GenreMapScene, visible: CGRect, in context: CGContext) -> [(id: String, frame: CGRect)] {
        let candidates = scene.namePriority.compactMap { genre -> (id: String, frame: CGRect)? in
            guard visible.contains(genre.point) else { return nil }
            return (genre.id, centered(genre.nameSize, at: viewport.screen(genre.point)))
        }
        let shown = Set(GenreLabelCulling.visible(candidates, avoiding: []))
        let drawn = candidates.filter { shown.contains($0.id) }
        for item in drawn {
            scene.genre(item.id)?.name.draw(in: item.frame)
            if item.id == scene.selectedGenreID {
                strokeSelection(around: item.frame, in: context)
            }
        }
        return drawn
    }

    private func strokeSelection(around frame: CGRect, in context: CGContext) {
        let box = frame.insetBy(dx: -Self.selectionPadding.width, dy: -Self.selectionPadding.height)
        context.addPath(UIBezierPath(roundedRect: box, cornerRadius: box.height / 2).cgPath)
        context.setStrokeColor(DSColor.textPrimary.uiColor.cgColor)
        context.setLineWidth(Self.selectionLineWidth)
        context.strokePath()
    }

    private func centered(_ size: CGSize, at center: CGPoint) -> CGRect {
        CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2, width: size.width, height: size.height)
    }

    // MARK: - 접근성

    /// 그림판 한 장에는 글자마다 요소가 생기지 않으므로 내 영역·인접 미개척 장르의 요소를 따로 만든다(ADR-0024).
    private func rebuildAccessibility() {
        genreElements = (scene?.accessibleGenres ?? []).map { genre in
            let element = GenreMapAccessibilityElement(accessibilityContainer: self)
            element.accessibilityLabel = genre.accessibilityLabel
            element.accessibilityValue = genre.accessibilityValue
            element.accessibilityTraits = .button
            element.onActivate = { [weak self] in self?.onActivate?(genre.id) }
            return element
        }
        accessibilityElements = genreElements
        updateAccessibilityFrames()
    }

    private func updateAccessibilityFrames() {
        guard let scene else { return }
        for (element, genre) in zip(genreElements, scene.accessibleGenres) {
            element.accessibilityFrameInContainerSpace = centered(genre.nameSize, at: viewport.screen(genre.point))
        }
    }
}

/// 지도 장르 하나의 접근성 요소. VoiceOver로 실행하면 그 장르 시트를 연다.
final class GenreMapAccessibilityElement: UIAccessibilityElement {
    var onActivate: (() -> Void)?

    override func accessibilityActivate() -> Bool {
        onActivate?()
        return true
    }
}

extension GenreTier {
    var accessibilityText: String {
        switch self {
        case .mine(let count): "내 영역, 기록 \(count)곡"
        case .adjacentUnexplored: "인접 미개척"
        case .distant: "원거리"
        }
    }
}
