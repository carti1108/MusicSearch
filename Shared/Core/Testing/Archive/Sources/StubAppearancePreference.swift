import SharedCommonDomain

@MainActor
public final class StubAppearancePreference: AppearancePreference {
    public var mode: AppearanceMode

    public init(mode: AppearanceMode = .system) {
        self.mode = mode
    }

    public func select(_ mode: AppearanceMode) { self.mode = mode }
}
