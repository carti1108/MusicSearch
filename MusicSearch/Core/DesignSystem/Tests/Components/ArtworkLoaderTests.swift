import Testing
import UIKit
@testable import MSDesignSystem

@MainActor @Suite struct ArtworkLoaderTests {
    @Test func nilURLShowsPlaceholder() async {
        let loader = ArtworkLoader()
        await loader.load(.remote(nil), targetSize: CGSize(width: 48, height: 48), using: FailingLoader())
        #expect(loader.phase.isPlaceholder)
    }

    @Test func successShowsImage() async {
        let loader = ArtworkLoader()
        await loader.load(.remote(URL(string: "https://a.test/1.jpg")), targetSize: CGSize(width: 48, height: 48), using: ImmediateLoader())
        #expect(loader.phase.image != nil)
    }

    @Test func failureShowsPlaceholder() async {
        let loader = ArtworkLoader()
        await loader.load(.remote(URL(string: "https://a.test/1.jpg")), targetSize: CGSize(width: 48, height: 48), using: FailingLoader())
        #expect(loader.phase.isPlaceholder)
    }

    @Test func invalidDataShowsPlaceholder() async {
        let loader = ArtworkLoader()
        await loader.load(.data(Data([0x00, 0x01])), targetSize: .zero, using: FailingLoader())
        #expect(loader.phase.isPlaceholder)
    }

    @Test func pngDataShowsImage() async {
        let png = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).pngData { _ in }
        let loader = ArtworkLoader()
        await loader.load(.data(png), targetSize: .zero, using: FailingLoader())
        #expect(loader.phase.image != nil)
    }

    @Test func ignoresStaleResult() async {
        let a = URL(string: "https://a.test/a.jpg")!, b = URL(string: "https://a.test/b.jpg")!
        let controlled = ControlledImageLoader()
        let loader = ArtworkLoader()
        async let first: Void = loader.load(.remote(a), targetSize: .zero, using: controlled)
        async let second: Void = loader.load(.remote(b), targetSize: .zero, using: controlled)
        await controlled.resume(b, with: .imageB)
        await controlled.resume(a, with: .imageA)
        _ = await (first, second)
        #expect(loader.phase.image === ControlledImageLoader.imageB)
    }
}

private struct ImmediateLoader: DSImageLoading {
    func loadImage(from url: URL, targetSize: CGSize) async throws -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in }
    }
}

private struct FailingLoader: DSImageLoading {
    func loadImage(from url: URL, targetSize: CGSize) async throws -> UIImage {
        throw URLError(.badServerResponse)
    }
}

/// URL별 응답 순서를 테스트가 정한다. `resume`이 요청보다 먼저 와도 결과를 보관했다가 돌려준다.
private actor ControlledImageLoader: DSImageLoading {
    enum Fixture {
        case imageA, imageB

        var image: UIImage {
            switch self {
            case .imageA: ControlledImageLoader.imageA
            case .imageB: ControlledImageLoader.imageB
            }
        }
    }

    static let imageA = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in }
    static let imageB = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in }

    private var waiting: [URL: CheckedContinuation<UIImage, Never>] = [:]
    private var ready: [URL: UIImage] = [:]

    func loadImage(from url: URL, targetSize: CGSize) async throws -> UIImage {
        if let image = ready.removeValue(forKey: url) { return image }
        return await withCheckedContinuation { waiting[url] = $0 }
    }

    func resume(_ url: URL, with fixture: Fixture) {
        if let continuation = waiting.removeValue(forKey: url) {
            continuation.resume(returning: fixture.image)
        } else {
            ready[url] = fixture.image
        }
    }
}
