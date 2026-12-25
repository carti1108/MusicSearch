import SwiftUI
import UIKit

/// 디자인 시스템 아이콘. raw value가 SF Symbol 이름이다.
public enum DSIcon: String, CaseIterable, Sendable {
    case search = "magnifyingglass"
    case folder = "folder.fill"
    case back = "chevron.left"
    case close = "xmark"
    case plus = "plus"
    case minus = "minus"
    case filter = "line.3.horizontal.decrease.circle"
    /// 필터가 걸려 있을 때
    case filterActive = "line.3.horizontal.decrease.circle.fill"
    case flame = "flame.fill"
    case mic = "music.mic"
    case home = "house.fill"
    case chart = "chart.bar.fill"
    case gear = "gearshape.fill"
    case star = "star.fill"
    case starHalf = "star.leadinghalf.filled"
    case starEmpty = "star"
    case bookmark = "bookmark.fill"
    case more = "ellipsis"
    case note = "music.note"
    case cloudRain = "cloud.rain.fill"
    case check = "checkmark"
    case info = "info.circle.fill"
    case warning = "exclamationmark.circle.fill"
    case list = "list.bullet"
    case carousel = "rectangle.stack"
    /// 크레이트(담아 둔 곡 상자)
    case crate = "shippingbox"
    case heart = "heart"
    case heartFill = "heart.fill"
    case previous = "backward.fill"
    case next = "forward.fill"
    case play = "play.fill"
    case pause = "pause.fill"
    case openExternal = "arrow.up.right"

    public var image: Image {
        Image(systemName: rawValue)
    }

    public var uiImage: UIImage? {
        UIImage(systemName: rawValue)
    }
}
