@MainActor
public protocol MusicRecognitionViewFactory: AnyObject {
    func makeMusicRecognitionView() -> any MusicRecognitionViewContract
}
