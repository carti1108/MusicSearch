@MainActor
public protocol GenreMapViewFactory: AnyObject {
    func makeGenreMapView() -> any GenreMapViewContract
}
