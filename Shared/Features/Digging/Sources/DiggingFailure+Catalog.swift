import SharedFeatureDiggingInterface
import SharedSearchDomain

extension DiggingFailure {
    init(_ error: MusicCatalogError) {
        switch error {
        case .rateLimited: self = .rateLimited
        case .unavailable, .cancelled, .malformedResponse: self = .unavailable
        }
    }
}
