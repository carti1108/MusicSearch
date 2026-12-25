import RIBs

@MainActor
public protocol DiggingBuildable: Buildable {
    func build(listener: any DiggingListener, origin: DiggingOrigin) -> any DiggingRouting
}
