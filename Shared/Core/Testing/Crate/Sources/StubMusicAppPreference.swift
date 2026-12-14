import SharedCommonDomain

@MainActor
public final class StubMusicAppPreference: MusicAppPreference {
    public var selectedApp: MusicApp

    public init(selectedApp: MusicApp = .spotify) {
        self.selectedApp = selectedApp
    }

    public func select(_ app: MusicApp) { selectedApp = app }
}
