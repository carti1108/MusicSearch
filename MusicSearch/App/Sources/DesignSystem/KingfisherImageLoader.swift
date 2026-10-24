import Kingfisher
import MSDesignSystem
import UIKit

/// 디자인 시스템 이미지 로딩을 Kingfisher(디스크·메모리 캐시, 다운샘플링)로 처리한다.
final class KingfisherImageLoader: DSImageLoading {
	private static let fallbackSize = CGSize(width: 300, height: 300)

	private let scale: CGFloat

	init(scale: CGFloat) {
		self.scale = scale
	}

	func loadImage(from url: URL, targetSize: CGSize) async throws -> UIImage {
		let size = targetSize == .zero ? Self.fallbackSize : targetSize
		let result = try await KingfisherManager.shared.retrieveImage(
			with: url,
			options: [
				.processor(DownsamplingImageProcessor(size: size)),
				.scaleFactor(scale),
				.cacheOriginalImage
			]
		)
		return result.image
	}
}
