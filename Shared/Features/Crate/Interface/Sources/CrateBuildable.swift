import RIBs

@MainActor
public protocol CrateBuildable: Buildable {
    func build(listener: any CrateListener) -> any CrateRouting
}
