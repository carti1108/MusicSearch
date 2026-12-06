import RIBs
import SharedCrateDomain

@MainActor
public protocol GenreCrateBuildable: Buildable {
    func build(listener: any GenreCrateListener, genre: CrateGenre) -> any ViewableRouting
}
