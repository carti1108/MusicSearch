import RIBs

@MainActor
public protocol MyChecklistBuildable: Buildable {
    func build(listener: any MyChecklistListener) -> any ViewableRouting
}
