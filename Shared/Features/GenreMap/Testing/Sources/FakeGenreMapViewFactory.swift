import SharedFeatureGenreMapInterface

@MainActor
public final class FakeGenreMapViewFactory: GenreMapViewFactory {
    public private(set) var views: [FakeGenreMapView] = []

    public init() {}

    public func makeGenreMapView() -> any GenreMapViewContract {
        let view = FakeGenreMapView()
        views.append(view)
        return view
    }
}
