import SharedFeatureMusicRecognitionInterface

@MainActor
public final class FakeMusicRecognitionViewFactory: MusicRecognitionViewFactory {
    public private(set) var views: [FakeMusicRecognitionView] = []

    public init() {}

    public func makeMusicRecognitionView() -> any MusicRecognitionViewContract {
        let view = FakeMusicRecognitionView()
        views.append(view)
        return view
    }
}
