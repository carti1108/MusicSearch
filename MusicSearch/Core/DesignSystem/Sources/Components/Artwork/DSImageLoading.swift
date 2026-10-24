import os
import SwiftUI
import UIKit

/// 원격 이미지를 불러오는 방법. 앱 조립 지점에서 구현(예: Kingfisher)을 주입한다.
public protocol DSImageLoading: Sendable {
    /// - Parameter targetSize: 표시할 크기(포인트). 구현은 이 크기로 다운샘플링할 수 있다.
    func loadImage(from url: URL, targetSize: CGSize) async throws -> UIImage
}

/// 전역 이미지 로더. 주입하지 않으면 메모리 캐시만 쓰는 URLSession 로더를 쓴다.
public enum DSImageLoaders {
    private static let storage = OSAllocatedUnfairLock<any DSImageLoading>(initialState: URLSessionImageLoader())

    public static func configure(_ loader: any DSImageLoading) {
        storage.withLock { $0 = loader }
    }

    public static var current: any DSImageLoading {
        storage.withLock { $0 }
    }
}

extension EnvironmentValues {
    @Entry public var dsImageLoader: any DSImageLoading = DSImageLoaders.current
}

/// 기본 로더. 다운샘플링 없이 원본을 디코딩하고 URL 단위로 메모리에 캐시한다.
final class URLSessionImageLoader: DSImageLoading, @unchecked Sendable {
    // NSCache는 스레드 안전하지만 Sendable로 표시되어 있지 않다.
    private let cache = NSCache<NSURL, UIImage>()
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func loadImage(from url: URL, targetSize: CGSize) async throws -> UIImage {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }
        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        guard let image = UIImage(data: data) else {
            throw URLError(.cannotDecodeContentData)
        }
        cache.setObject(image, forKey: url as NSURL)
        return image
    }
}
