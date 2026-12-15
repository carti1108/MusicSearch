import RIBs

@MainActor
public protocol StatsBuildable: Buildable {
    func build(listener: any StatsListener) -> any StatsRouting
}
