import RIBs

@MainActor
public protocol SearchBuildable: Buildable {
    func build(listener: any SearchListener) -> any ViewableRouting
}
