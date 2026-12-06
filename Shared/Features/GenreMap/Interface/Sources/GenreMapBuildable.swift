import RIBs

@MainActor
public protocol GenreMapBuildable: Buildable {
    func build(listener: any GenreMapListener) -> any ViewableRouting
}
