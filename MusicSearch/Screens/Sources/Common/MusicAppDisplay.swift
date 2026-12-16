import Foundation
import SharedCommonDomain

/// 음악 앱 이름과 듣기 버튼 글자(SET-002, ARC-023).
enum MusicAppDisplay {
    static func name(of app: MusicApp) -> String {
        switch app {
        case .spotify: "Spotify"
        case .appleMusic: "Apple Music"
        }
    }

    static func name(of service: ListenService) -> String {
        switch service {
        case .spotify: "Spotify"
        case .appleMusic: "Apple Music"
        case .youtubeMusic: "YouTube Music"
        case .melon: "멜론"
        }
    }

    static func listenTitle(_ app: MusicApp) -> String { "\(name(of: app))에서 듣기" }

    /// 다른 앱 하위 메뉴 이름.
    static let otherListenTitle = "다른 앱에서 듣기"

    /// 고른 앱을 뺀 서비스로 여는 항목. 제목·아티스트가 모두 비면 없다.
    static func otherListenOptions(_ app: MusicApp, _ target: ListenTarget) -> [ListenOption] {
        ListenService.others(than: app).compactMap { service in
            guard let url = service.listenLink(for: target).flatMap({ URL(string: $0.url) }) else { return nil }
            return ListenOption(title: "\(name(of: service))에서 듣기", url: url)
        }
    }

    /// 기록을 고른 앱으로 열 주소. 제목·아티스트가 모두 비면 없다.
    static func listenURL(_ app: MusicApp, _ target: ListenTarget) -> URL? {
        app.listenLink(for: target).flatMap { URL(string: $0.url) }
    }
}

/// 다른 앱에서 듣기 메뉴 항목 하나.
struct ListenOption: Equatable, Hashable {
    let title: String
    let url: URL
}
