import RIBs

@MainActor
public protocol MusicRecognitionBuildable: Buildable {
    func build(listener: any MusicRecognitionListener) -> any ViewableRouting
}
