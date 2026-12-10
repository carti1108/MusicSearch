import MSDesignSystem
import SharedGenreMapDomain
import SwiftUI
import UIKit

/// ＋/− 버튼이 캔버스에 보내는 확대·축소 요청. `id`가 바뀔 때마다 한 번 적용한다.
struct GenreMapZoomRequest: Equatable {
    static let step: CGFloat = 2

    let id: Int
    let factor: CGFloat

    static let none = GenreMapZoomRequest(id: 0, factor: 1)

    func next(factor: CGFloat) -> GenreMapZoomRequest {
        GenreMapZoomRequest(id: id + 1, factor: factor)
    }
}

/// 세부장르 글자를 좌표에 놓은 평면(MAP-001). 밀어서 움직이고, 오므리기·두 번 탭·두 손가락 탭·＋/−로 확대·축소한다.
struct GenreMapCanvas: UIViewRepresentable {
    let genres: [ClassifiedGenre]
    let focusGenreID: String?
    let zoomRequest: GenreMapZoomRequest
    let onTap: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> GenreMapScrollView {
        let scrollView = GenreMapScrollView()
        scrollView.minimumZoomScale = GenreMapPlane.minimumZoom
        scrollView.maximumZoomScale = GenreMapPlane.maximumZoom
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.backgroundColor = .clear
        scrollView.delegate = context.coordinator
        scrollView.addSubview(context.coordinator.plane)
        scrollView.contentSize = context.coordinator.plane.bounds.size
        context.coordinator.installZoomGestures(on: scrollView)
        scrollView.onLayout = { [weak coordinator = context.coordinator] in coordinator?.layoutChanged(in: $0) }
        return scrollView
    }

    func updateUIView(_ scrollView: GenreMapScrollView, context: Context) {
        let coordinator = context.coordinator
        coordinator.onTap = onTap
        coordinator.update(genres, focusGenreID: focusGenreID, traits: scrollView.traitCollection)
        coordinator.layoutChanged(in: scrollView)
        coordinator.apply(zoomRequest, to: scrollView)
    }

    @MainActor
    final class Coordinator: NSObject, UIScrollViewDelegate {
        let plane = UIView(frame: CGRect(x: 0, y: 0, width: GenreMapPlane.side, height: GenreMapPlane.side))
        var onTap: (String) -> Void = { _ in }
        private var labels: [String: GenreLabel] = [:]
        /// 마지막으로 자리를 푼 입력(장르 ID와 원래 자리). 같으면 다시 풀지 않는다.
        private var laidOut: [String: CGRect] = [:]
        /// 처음 받은 지도에서 한 번만 맞춘다. 그 뒤로는 사용자가 둔 자리를 지킨다.
        private var pendingFocus: String??
        private var hasFocused = false
        private var lastZoomRequestID = GenreMapZoomRequest.none.id

        func update(_ genres: [ClassifiedGenre], focusGenreID: String?, traits: UITraitCollection) {
            let visibleIDs = Set(genres.map(\.node.id))
            for (id, label) in labels where !visibleIDs.contains(id) {
                label.removeFromSuperview()
                labels[id] = nil
            }
            for genre in genres {
                let label = labels[genre.node.id] ?? makeLabel(id: genre.node.id)
                label.apply(genre, traits: traits)
            }
            placeLabels(genres)
            if !hasFocused, !genres.isEmpty {
                pendingFocus = .some(focusGenreID)
            }
        }

        /// 크기가 바뀔 때마다 작은 평면을 가운데에 두고, 처음 한 번은 포커스 장르로 옮긴다.
        func layoutChanged(in scrollView: UIScrollView) {
            centerPlane(in: scrollView)
            focusIfReady(in: scrollView)
        }

        func apply(_ request: GenreMapZoomRequest, to scrollView: UIScrollView) {
            guard request.id != lastZoomRequestID else { return }
            lastZoomRequestID = request.id
            let visibleCenter = CGPoint(
                x: (scrollView.contentOffset.x + scrollView.bounds.width / 2) / scrollView.zoomScale,
                y: (scrollView.contentOffset.y + scrollView.bounds.height / 2) / scrollView.zoomScale
            )
            zoom(scrollView, by: request.factor, around: visibleCenter)
        }

        func installZoomGestures(on scrollView: UIScrollView) {
            let doubleTap = UITapGestureRecognizer(target: self, action: #selector(doubleTapped(_:)))
            doubleTap.numberOfTapsRequired = 2
            scrollView.addGestureRecognizer(doubleTap)
            let twoFingerTap = UITapGestureRecognizer(target: self, action: #selector(twoFingerTapped(_:)))
            twoFingerTap.numberOfTouchesRequired = 2
            scrollView.addGestureRecognizer(twoFingerTap)
        }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            plane
        }

        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            centerPlane(in: scrollView)
        }

        @objc private func doubleTapped(_ gesture: UITapGestureRecognizer) {
            guard let scrollView = gesture.view as? UIScrollView else { return }
            zoom(scrollView, by: GenreMapZoomRequest.step, around: gesture.location(in: plane))
        }

        @objc private func twoFingerTapped(_ gesture: UITapGestureRecognizer) {
            guard let scrollView = gesture.view as? UIScrollView else { return }
            zoom(scrollView, by: 1 / GenreMapZoomRequest.step, around: gesture.location(in: plane))
        }

        /// 평면 좌표 `point`를 가운데에 두고 배율을 `factor`배 한다. 최소·최대 배율에서 멈춘다.
        private func zoom(_ scrollView: UIScrollView, by factor: CGFloat, around point: CGPoint) {
            let scale = min(max(scrollView.zoomScale * factor, scrollView.minimumZoomScale), scrollView.maximumZoomScale)
            let size = CGSize(width: scrollView.bounds.width / scale, height: scrollView.bounds.height / scale)
            let rect = CGRect(x: point.x - size.width / 2, y: point.y - size.height / 2, width: size.width, height: size.height)
            scrollView.zoom(to: rect, animated: true)
        }

        /// 원래 좌표에 글자를 놓고 겹친 글자를 밀어낸다. 입력이 같으면 다시 풀지 않는다.
        private func placeLabels(_ genres: [ClassifiedGenre]) {
            let ids = genres.map(\.node.id)
            let positions = GenreMapPlane.spreadPositions(of: genres)
            let original = genres.compactMap { genre -> CGRect? in
                guard let label = labels[genre.node.id], let center = positions[genre.node.id] else { return nil }
                let size = label.bounds.size
                return CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2, width: size.width, height: size.height)
            }
            let input = Dictionary(uniqueKeysWithValues: zip(ids, original))
            guard input != laidOut else { return }
            laidOut = input
            for (id, frame) in zip(ids, GenreLabelLayout.separate(original)) {
                labels[id]?.frame = frame
            }
        }

        private func centerPlane(in scrollView: UIScrollView) {
            let horizontal = max((scrollView.bounds.width - scrollView.contentSize.width) / 2, 0)
            let vertical = max((scrollView.bounds.height - scrollView.contentSize.height) / 2, 0)
            scrollView.contentInset = UIEdgeInsets(top: vertical, left: horizontal, bottom: vertical, right: horizontal)
        }

        /// 포커스 장르 글자(없으면 평면 가운데)를 원래 크기로 화면 가운데에 둔다.
        private func focusIfReady(in scrollView: UIScrollView) {
            guard let focusGenreID = pendingFocus, scrollView.bounds.width > 0 else { return }
            pendingFocus = nil
            hasFocused = true
            let focus = focusGenreID.flatMap { labels[$0]?.center } ?? GenreMapPlane.center
            scrollView.zoomScale = 1
            let size = scrollView.bounds.size
            let maxOffset = CGPoint(
                x: max(scrollView.contentSize.width - size.width, 0),
                y: max(scrollView.contentSize.height - size.height, 0)
            )
            scrollView.contentOffset = CGPoint(
                x: min(max(focus.x - size.width / 2, 0), maxOffset.x),
                y: min(max(focus.y - size.height / 2, 0), maxOffset.y)
            )
        }

        private func makeLabel(id: String) -> GenreLabel {
            let label = GenreLabel(genreID: id)
            label.onActivate = { [weak self] in self?.onTap(id) }
            plane.addSubview(label)
            labels[id] = label
            return label
        }
    }
}

/// 레이아웃 때마다 알려 주는 스크롤 뷰. 크기가 정해진 뒤에 처음 위치를 잡는다.
final class GenreMapScrollView: UIScrollView {
    var onLayout: ((UIScrollView) -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayout?(self)
    }
}

/// 세부장르 글자 하나. 누르거나 VoiceOver로 실행하면 그 장르 시트를 연다.
final class GenreLabel: UILabel {
    let genreID: String
    var onActivate: (() -> Void)?

    init(genreID: String) {
        self.genreID = genreID
        super.init(frame: .zero)
        isUserInteractionEnabled = true
        isAccessibilityElement = true
        accessibilityTraits = .button
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 글자 내용과 크기만 정한다. 자리는 캔버스가 겹침을 풀어 정한다.
    func apply(_ genre: ClassifiedGenre, traits: UITraitCollection) {
        let style = GenreLabelStyle(tier: genre.tier)
        text = genre.node.displayName
        font = style.typography.uiFont(compatibleWith: traits)
        textColor = style.color.uiColor
        accessibilityLabel = genre.node.displayName
        accessibilityValue = genre.tier.accessibilityText
        bounds.size = sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
    }

    override func accessibilityActivate() -> Bool {
        onActivate?()
        return true
    }

    @objc private func tapped() {
        onActivate?()
    }
}

private extension GenreTier {
    var accessibilityText: String {
        switch self {
        case .mine(let count): "내 영역, 기록 \(count)곡"
        case .adjacentUnexplored: "인접 미개척"
        case .distant: "원거리"
        }
    }
}
