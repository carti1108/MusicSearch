import AVFoundation
import MediaPlayer
import SharedCommonDomain
import UIKit

/// AVPlayer로 30초 미리듣기를 재생한다(COM-009).
/// - 무음 스위치가 켜져 있어도 소리가 나도록 `.playback` 세션을 쓴다(COM-009-G).
/// - 새로 재생하면 이전 재생은 바로 멈추고, `stop()`은 짧게 줄여 멈춘다(COM-009-E).
/// - 멈추면 세션을 내려놓으며 다른 앱 오디오가 다시 재생되게 알린다(COM-009-I).
/// - 앱을 벗어나도 계속 재생하고 잠금화면에 곡 정보를 보인다. 잠금화면·이어폰의 일시정지는 정지로 처리한다(COM-009-J).
/// - 끼어들기나 이어폰 빠짐으로 끊기면 `.interrupted`를 알리고 멈춘다(COM-009-K).
@MainActor
public final class AudioPreviewPlayerImpl: AudioPreviewPlayer {
    private static let progressInterval = CMTime(seconds: 0.1, preferredTimescale: 600)
    private static let fadeDuration: Duration = .milliseconds(300)
    private static let fadeSteps = 6
    private static let previewDuration: Double = 30

    private let player = AVPlayer()
    private var continuation: AsyncStream<AudioPreviewEvent>.Continuation?
    private var timeObserver: Any?
    private var itemObservers: [any NSObjectProtocol] = []
    private var sessionObservers: [any NSObjectProtocol] = []
    private var statusObservation: NSKeyValueObservation?
    private var fadeTask: Task<Void, Never>?
    private var artworkTask: Task<Void, Never>?

    public init() {
        observeSession()
        registerRemoteCommands()
    }

    public func play(url: String, info: AudioPreviewInfo) -> AsyncStream<AudioPreviewEvent> {
        let (stream, continuation) = AsyncStream.makeStream(of: AudioPreviewEvent.self)
        endCurrent()
        guard let url = URL(string: url) else {
            continuation.yield(.failed)
            continuation.finish()
            releaseSession()
            return stream
        }
        self.continuation = continuation
        Self.activatePlaybackSession()
        let item = AVPlayerItem(url: url)
        observe(item)
        player.replaceCurrentItem(with: item)
        player.volume = 1
        player.play()
        showNowPlaying(info)
        return stream
    }

    public func stop() {
        guard continuation != nil else { return }
        let player = self.player
        endCurrent(pausing: false)
        fadeTask = Task { @MainActor [weak self] in
            let step = Self.fadeDuration / Self.fadeSteps
            for index in (0..<Self.fadeSteps).reversed() {
                try? await Task.sleep(for: step)
                guard !Task.isCancelled else { return }
                player.volume = Float(index) / Float(Self.fadeSteps)
            }
            player.pause()
            player.replaceCurrentItem(with: nil)
            self?.releaseSession()
        }
    }

    // MARK: - 재생 하나의 관찰

    /// 지금 재생의 스트림과 관찰을 끝낸다. 진행 중인 페이드아웃도 멈춘다. 세션은 그대로 둔다.
    private func endCurrent(pausing: Bool = true) {
        fadeTask?.cancel()
        fadeTask = nil
        artworkTask?.cancel()
        artworkTask = nil
        if let timeObserver { player.removeTimeObserver(timeObserver) }
        timeObserver = nil
        itemObservers.forEach(NotificationCenter.default.removeObserver)
        itemObservers = []
        statusObservation = nil
        continuation?.finish()
        continuation = nil
        if pausing { player.pause() }
    }

    private func observe(_ item: AVPlayerItem) {
        timeObserver = player.addPeriodicTimeObserver(forInterval: Self.progressInterval, queue: .main) { [weak self] time in
            MainActor.assumeIsolated { self?.continuation?.yield(.progress(seconds: time.seconds)) }
        }
        let center = NotificationCenter.default
        itemObservers = [
            center.addObserver(forName: AVPlayerItem.didPlayToEndTimeNotification, object: item, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.finish(with: .finished) }
            },
            center.addObserver(forName: AVPlayerItem.failedToPlayToEndTimeNotification, object: item, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.finish(with: .failed) }
            },
        ]
        statusObservation = item.observe(\.status) { [weak self] item, _ in
            guard item.status == .failed else { return }
            Task { @MainActor in self?.finish(with: .failed) }
        }
    }

    private func finish(with event: AudioPreviewEvent) {
        guard continuation != nil else { return }
        continuation?.yield(event)
        endCurrent()
        releaseSession()
    }

    /// 사용자가 잠금화면·이어폰으로 멈췄다. 화면에는 끊김으로 알리고 줄이며 멈춘다(COM-009-J).
    private func stopFromRemote() {
        guard continuation != nil else { return }
        continuation?.yield(.interrupted)
        stop()
    }

    // MARK: - 오디오 세션

    private static func activatePlaybackSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    /// 잠금화면 정보를 지우고 세션을 내려놓아 다른 앱 오디오가 다시 재생되게 한다(COM-009-I).
    private func releaseSession() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// 끼어들기(전화·Siri·다른 앱)와 이어폰 빠짐을 끊김으로 알린다(COM-009-K).
    private func observeSession() {
        let center = NotificationCenter.default
        sessionObservers = [
            center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
                let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                guard raw.flatMap(AVAudioSession.InterruptionType.init) == .began else { return }
                MainActor.assumeIsolated { self?.finish(with: .interrupted) }
            },
            center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] note in
                let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
                guard raw.flatMap(AVAudioSession.RouteChangeReason.init) == .oldDeviceUnavailable else { return }
                MainActor.assumeIsolated { self?.finish(with: .interrupted) }
            },
        ]
    }

    // MARK: - 잠금화면·제어 센터

    /// 미리듣기에는 일시정지가 없어 일시정지·토글·정지 명령을 모두 정지로 받는다. 다시 재생은 앱에서만 한다.
    private func registerRemoteCommands() {
        Self.registerRemoteStop { [weak self] in
            Task { @MainActor in self?.stopFromRemote() }
        }
    }

    /// MediaPlayer가 핸들러를 어느 큐에서 부를지 정하지 않으므로 메인 액터 밖에서 등록한다.
    private nonisolated static func registerRemoteStop(_ onStop: @escaping @Sendable () -> Void) {
        let commands = MPRemoteCommandCenter.shared()
        commands.playCommand.isEnabled = false
        for command in [commands.pauseCommand, commands.togglePlayPauseCommand, commands.stopCommand] {
            command.isEnabled = true
            command.addTarget { _ in
                onStop()
                return .success
            }
        }
    }

    private func showNowPlaying(_ info: AudioPreviewInfo) {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: info.title,
            MPMediaItemPropertyArtist: info.artist,
            MPMediaItemPropertyPlaybackDuration: Self.previewDuration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: 0.0,
            MPNowPlayingInfoPropertyPlaybackRate: 1.0,
        ]
        guard let artworkURL = info.artworkURL.flatMap(URL.init(string:)) else { return }
        artworkTask = Task { @MainActor [weak self] in
            guard let (data, _) = try? await URLSession.shared.data(from: artworkURL),
                  let image = UIImage(data: data),
                  !Task.isCancelled, self?.continuation != nil else { return }
            MPNowPlayingInfoCenter.default().nowPlayingInfo?[MPMediaItemPropertyArtwork] = Self.artwork(image)
        }
    }

    /// MediaPlayer가 이 클로저를 백그라운드 큐에서 부르므로 메인 액터 밖에서 만든다.
    private nonisolated static func artwork(_ image: UIImage) -> MPMediaItemArtwork {
        MPMediaItemArtwork(boundsSize: image.size) { _ in image }
    }
}
