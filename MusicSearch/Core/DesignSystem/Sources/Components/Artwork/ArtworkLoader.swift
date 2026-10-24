import Observation
import UIKit

/// `DSArtwork`의 로딩 상태. 마지막으로 요청한 source의 결과만 반영한다.
@MainActor @Observable
final class ArtworkLoader {
    enum Phase {
        case placeholder
        case loading
        case image(UIImage)
    }

    private(set) var phase: Phase = .placeholder
    private var latestRequestID = 0
    private var shownSource: DSArtworkSource?

    func load(_ source: DSArtworkSource, targetSize: CGSize, using loader: any DSImageLoading) async {
        // 다시 나타난 행이 같은 이미지를 플레이스홀더로 깜빡이지 않게 한다.
        if source == shownSource, phase.image != nil { return }
        latestRequestID += 1
        shownSource = nil
        let requestID = latestRequestID

        switch source {
        case .data(let data):
            show(data.flatMap(UIImage.init(data:)), for: source)
        case .remote(nil):
            phase = .placeholder
        case .remote(let url?):
            phase = .loading
            // 실패는 플레이스홀더로 보여 주는 것이 명세된 처리다.
            let image = try? await loader.loadImage(from: url, targetSize: targetSize)
            guard requestID == latestRequestID, !Task.isCancelled else { return }
            show(image, for: source)
        }
    }

    private func show(_ image: UIImage?, for source: DSArtworkSource) {
        phase = image.map(Phase.image) ?? .placeholder
        shownSource = image == nil ? nil : source
    }
}

extension ArtworkLoader.Phase {
    var isPlaceholder: Bool {
        if case .placeholder = self { true } else { false }
    }

    var image: UIImage? {
        if case .image(let image) = self { image } else { nil }
    }
}
