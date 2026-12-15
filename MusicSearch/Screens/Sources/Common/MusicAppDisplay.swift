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

    static func listenTitle(_ app: MusicApp) -> String { "\(name(of: app))에서 듣기" }

    /// 기록을 고른 앱으로 열 주소. 제목·아티스트가 모두 비면 없다.
    static func listenURL(_ app: MusicApp, _ target: ListenTarget) -> URL? {
        app.listenLink(for: target).flatMap { URL(string: $0.url) }
    }
}
