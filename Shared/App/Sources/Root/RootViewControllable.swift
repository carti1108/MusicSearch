import RIBs

/// 앱의 네 탭. 순서는 아카이브 · 지도 · 통계 · 설정(ARC-024).
public enum RootTab: Hashable, Sendable {
    case archive
    case genreMap
    /// 많이 들은 아티스트(ARC-024).
    case stats
    /// 음악 앱 선택·Spotify 계정(SET-001, SET-002).
    case settings
}

/// 루트 뷰에서 자식 화면이 놓이는 자리.
public enum RootSlot: Hashable, Sendable {
    /// 탭 하나의 첫 화면.
    case tab(RootTab)
    /// 아카이브 탭 위에 쌓는 화면(폴더, 폴더 상세). 보낸 순서대로 쌓는다.
    case stack
    /// 탭과 쌓인 화면 위에 띄우는 화면(기록 화면).
    case modal
}

/// 루트 뷰 계약. 플랫폼이 구현한다.
@MainActor
public protocol RootViewControllable: ViewControllable {
    func show(_ child: any ViewControllable, in slot: RootSlot)
    /// 없는 화면이면 아무 일도 하지 않는다.
    func hide(_ child: any ViewControllable)
    /// 지금 보이는 탭. 사용자가 탭바로 옮긴 것도 반영한다.
    var visibleTab: RootTab { get }
    func select(_ tab: RootTab)
}
