import Foundation
import MSDomain

@MainActor
public final class MockFetchTrackDeepLinkUseCase: FetchTrackDeepLinkUseCase {
    public init() {}
    public func execute(track: Track) async -> URL? { nil }
}
