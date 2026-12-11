import Foundation
import SharedCrateDomain
import SharedFeatureGenreCrateInterface

/// 크레이트 화면이 그릴 내용 한 가지(MAP-002).
enum GenreCrateContent: Equatable {
    case loading
    case message(String, isRetryAvailable: Bool)
    case tracks([CrateTrack])

    init(_ state: GenreCrateViewState) {
        if state.isLoading {
            self = .loading
        } else if let message = state.message {
            self = .message(message, isRetryAvailable: state.isRetryAvailable)
        } else {
            self = .tracks(state.tracks)
        }
    }
}

extension CrateTrack {
    /// 커버는 크게 그리므로 큰 이미지를 먼저 쓴다.
    var crateCoverURL: URL? {
        (imageURL ?? thumbnailURL).flatMap(URL.init(string:))
    }

    /// 외부 앱 버튼이 여는 주소(고른 음악 앱 딥링크 또는 검색 링크, MAP-002·SET-002).
    /// 서버가 준 문자열이므로 웹·음악 앱 스킴만 연다.
    var crateExternalURL: URL? {
        guard let url = link.flatMap({ URL(string: $0.url) }),
              let scheme = url.scheme?.lowercased(),
              Self.openableSchemes.contains(scheme)
        else { return nil }
        return url
    }

    private static let openableSchemes: Set<String> = ["https", "http", "spotify", "music"]
}

extension [CrateTrack] {
    /// 이전·다음 버튼이 옮겨 갈 곡. 처음 앞이나 마지막 뒤면 nil.
    func crateTrackID(from id: String, by offset: Int) -> String? {
        guard let index = firstIndex(where: { $0.id == id }), indices.contains(index + offset) else { return nil }
        return self[index + offset].id
    }
}

/// 미리듣기 진행 바와 시간 글자(COM-009, 30초).
struct GenreCratePreviewTime: Equatable {
    let elapsed: Double
    var duration: Double = GenreCrateViewState.previewDuration

    var fraction: Double {
        guard duration > 0 else { return 0 }
        return min(max(elapsed / duration, 0), 1)
    }

    var elapsedText: String { Self.text(Int(elapsed.rounded(.down))) }

    /// 남은 시간은 올려서 보인다. 0초가 될 때 끝난다.
    var remainingText: String { "-" + Self.text(Int((duration - elapsed).rounded(.up))) }

    private static func text(_ seconds: Int) -> String {
        let whole = max(seconds, 0)
        return "\(whole / 60):" + (whole % 60 < 10 ? "0" : "") + "\(whole % 60)"
    }
}
