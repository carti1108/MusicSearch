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

/// 캔버스가 그리는 지도 한 장의 내용(MAP-001).
struct GenreMapContent: Equatable {
    var genres: [ClassifiedGenre]
    var categoryCenters: [GenreCategoryCenter]
    var connections: [GenreConnection]
    var selectedGenreID: String?
}

/// 모든 세부장르를 점으로 놓은 평면(MAP-001, ADR-0024). 밀어서 움직이고, 오므리기·두 번 탭·두 손가락 탭·＋/−로 확대·축소한다.
/// 스크롤 뷰는 빈 평면으로 확대·이동만 맡고, 그 위 그림판이 보이는 부분을 한 번에 다시 그린다.
struct GenreMapCanvas: UIViewRepresentable {
    let content: GenreMapContent
    let focusGenreID: String?
    let zoomRequest: GenreMapZoomRequest
    /// 모드가 바뀌면 `updateUIView`가 다시 불리도록 읽어 둔다.
    @Environment(\.colorScheme) private var colorScheme
    let onTap: (String) -> Void
    /// 고를 장르가 없는 빈 곳을 탭했을 때(MAP-001). 열린 시트를 닫는다.
    let onEmptyTap: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> GenreMapContainerView {
        let container = GenreMapContainerView()
        let scrollView = container.scrollView
        scrollView.minimumZoomScale = GenreMapPlane.minimumZoom
        scrollView.maximumZoomScale = GenreMapPlane.maximumZoom
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.backgroundColor = .clear
        scrollView.delegate = context.coordinator
        scrollView.addSubview(context.coordinator.plane)
        scrollView.contentSize = context.coordinator.plane.bounds.size
        context.coordinator.drawing = container.drawing
        context.coordinator.installGestures(on: scrollView)
        container.onLayout = { [weak coordinator = context.coordinator] in coordinator?.layoutChanged(in: $0) }
        return container
    }

    func updateUIView(_ container: GenreMapContainerView, context: Context) {
        let coordinator = context.coordinator
        coordinator.onTap = onTap
        coordinator.onEmptyTap = onEmptyTap
        coordinator.update(content, focusGenreID: focusGenreID, traits: container.traitCollection)
        coordinator.layoutChanged(in: container.scrollView)
        coordinator.apply(zoomRequest, to: container.scrollView)
    }

    @MainActor
    final class Coordinator: NSObject, UIScrollViewDelegate {
        let plane = UIView(frame: CGRect(x: 0, y: 0, width: GenreMapPlane.side, height: GenreMapPlane.side))
        weak var drawing: GenreMapDrawingView?
        var onTap: (String) -> Void = { _ in }
        var onEmptyTap: () -> Void = {}
        private var content: GenreMapContent?
        private var interfaceStyle: UIUserInterfaceStyle = .unspecified
        /// 처음 받은 지도에서 한 번만 맞춘다. 그 뒤로는 사용자가 둔 자리를 지킨다.
        private var pendingFocus: String??
        private var hasFocused = false
        private var lastZoomRequestID = GenreMapZoomRequest.none.id

        func update(_ content: GenreMapContent, focusGenreID: String?, traits: UITraitCollection) {
            let old = self.content.map { ($0, interfaceStyle) }
            if Self.needsNewScene(old: old, new: (content, traits.userInterfaceStyle)) {
                self.content = content
                interfaceStyle = traits.userInterfaceStyle
                drawing?.onActivate = { [weak self] in self?.onTap($0) }
                drawing?.scene = GenreMapScene(content: content, traits: traits)
            }
            if !hasFocused, !content.genres.isEmpty {
                pendingFocus = .some(focusGenreID)
            }
        }

        /// 장르 데이터나 다크·라이트 모드가 바뀌면 색을 다시 풀어 장면을 새로 만든다.
        nonisolated static func needsNewScene(
            old: (GenreMapContent, UIUserInterfaceStyle)?,
            new: (GenreMapContent, UIUserInterfaceStyle)
        ) -> Bool {
            guard let old else { return true }
            return old.0 != new.0 || old.1 != new.1
        }

        /// 크기가 바뀔 때마다 작은 평면을 가운데에 두고, 처음 한 번은 포커스 장르로 옮긴다.
        func layoutChanged(in scrollView: UIScrollView) {
            centerPlane(in: scrollView)
            focusIfReady(in: scrollView)
            redraw(scrollView)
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

        func installGestures(on scrollView: UIScrollView) {
            let doubleTap = UITapGestureRecognizer(target: self, action: #selector(doubleTapped(_:)))
            doubleTap.numberOfTapsRequired = 2
            scrollView.addGestureRecognizer(doubleTap)
            let twoFingerTap = UITapGestureRecognizer(target: self, action: #selector(twoFingerTapped(_:)))
            twoFingerTap.numberOfTouchesRequired = 2
            scrollView.addGestureRecognizer(twoFingerTap)
            let tap = UITapGestureRecognizer(target: self, action: #selector(tapped(_:)))
            tap.require(toFail: doubleTap)
            scrollView.addGestureRecognizer(tap)
        }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            plane
        }

        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            centerPlane(in: scrollView)
            redraw(scrollView)
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            redraw(scrollView)
        }

        private func redraw(_ scrollView: UIScrollView) {
            drawing?.viewport = GenreMapViewport(zoom: scrollView.zoomScale, offset: scrollView.contentOffset)
        }

        @objc private func tapped(_ gesture: UITapGestureRecognizer) {
            guard let drawing else { return }
            guard let id = drawing.genreID(at: gesture.location(in: drawing)) else {
                onEmptyTap()
                return
            }
            onTap(id)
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

        private func centerPlane(in scrollView: UIScrollView) {
            let horizontal = max((scrollView.bounds.width - scrollView.contentSize.width) / 2, 0)
            let vertical = max((scrollView.bounds.height - scrollView.contentSize.height) / 2, 0)
            scrollView.contentInset = UIEdgeInsets(top: vertical, left: horizontal, bottom: vertical, right: horizontal)
        }

        /// 포커스 장르 점(없으면 평면 가운데)을 원래 크기로 화면 가운데에 둔다.
        private func focusIfReady(in scrollView: UIScrollView) {
            guard let focusGenreID = pendingFocus, scrollView.bounds.width > 0 else { return }
            pendingFocus = nil
            hasFocused = true
            let focus = focusGenreID.flatMap { drawing?.scene?.position(of: $0) } ?? GenreMapPlane.center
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
    }
}

/// 스크롤 뷰와 그 위 그림판. 레이아웃 때마다 알려 크기가 정해진 뒤에 처음 위치를 잡는다.
final class GenreMapContainerView: UIView {
    let scrollView = UIScrollView()
    let drawing = GenreMapDrawingView()
    var onLayout: ((UIScrollView) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(scrollView)
        addSubview(drawing)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.frame = bounds
        drawing.frame = bounds
        onLayout?(scrollView)
    }
}
