import RIBs

/// 앱의 네 탭. 순서는 아카이브 · 지도 · 통계 · 설정(ARC-024).
public enum RootTab: CaseIterable, Hashable, Sendable {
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
    /// 그 탭의 첫 화면 위에 쌓는 화면. 탭마다 스택이 따로 있고 보낸 순서대로 쌓는다.
    case stack(RootTab)
    /// 탭과 쌓인 화면 위에 띄우는 화면(기록 화면).
    case modal
}

/// 루트 뷰 계약. 플랫폼이 구현한다.
@MainActor
public protocol RootViewControllable: ViewControllable {
    func show(_ child: any ViewControllable, in slot: RootSlot)
    /// 쌓인 화면이면 그 위의 화면도 함께 뺀다. 없는 화면이면 아무 일도 하지 않는다.
    func hide(_ child: any ViewControllable)
    /// `tab`에 쌓인 `old`와 그 위의 화면을 모두 빼고 그 자리에 `child`를 쌓는다. `old`가 없으면 맨 위에 쌓는다.
    /// `hide`와 `show`를 이어 부르면 전환이 겹쳐 새 화면이 사라질 수 있어 한 번에 바꾼다.
    func replace(_ old: any ViewControllable, with child: any ViewControllable, in tab: RootTab)
    /// 지금 보이는 탭. 사용자가 탭바로 옮긴 것도 반영한다.
    var visibleTab: RootTab { get }
    func select(_ tab: RootTab)
    /// 겹쳐 뜬 시트를 한꺼번에 닫는다. 화면이 직접 띄운 시트(지도의 세부장르 시트)도 닫고, 탭은 옮기지 않는다.
    func dismissSheets()
}
