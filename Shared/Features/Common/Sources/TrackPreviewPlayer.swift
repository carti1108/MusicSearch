import SharedCommonDomain

/// 곡 목록에서 고른 곡 하나를 미리듣는다(COM-009). 디깅과 크레이트 화면의 Interactor가 쓴다.
@MainActor
public final class TrackPreviewPlayer<ID: Hashable & Sendable> {
    private let player: any AudioPreviewPlayer
    private let onChange: @MainActor (TrackPreview<ID>) -> Void
    private let onUnavailable: @MainActor () -> Void
    private var preview = TrackPreview<ID>.idle
    private var playback: Task<Void, Never>?

    /// - Parameters:
    ///   - onChange: 상태가 바뀔 때마다 부른다.
    ///   - onUnavailable: 주소가 없거나 재생하지 못한 곡(COM-009-F).
    public init(
        player: any AudioPreviewPlayer,
        onChange: @escaping @MainActor (TrackPreview<ID>) -> Void,
        onUnavailable: @escaping @MainActor () -> Void
    ) {
        self.player = player
        self.onChange = onChange
        self.onUnavailable = onUnavailable
    }

    /// 찾거나 재생하던 곡이면 멈추고, 다른 곡이면 이전 곡을 멈추고 재생한다(COM-009-E).
    /// - Parameter findURL: 미리듣기 주소. 없으면 nil.
    public func toggle(_ id: ID, info: AudioPreviewInfo, findURL: @escaping @MainActor () async -> String?) {
        let isStopping = preview.id == id
        stop()
        guard !isStopping else { return }
        change(to: .loading(id))
        playback = Task { [weak self] in
            let url = await findURL()
            guard !Task.isCancelled else { return }
            await self?.play(id, url: url, info: info)
        }
    }

    public func stop() {
        playback?.cancel()
        playback = nil
        if case .playing = preview { player.stop() }
        change(to: .idle)
    }

    private func play(_ id: ID, url: String?, info: AudioPreviewInfo) async {
        guard let url else {
            fail()
            return
        }
        change(to: .playing(id, elapsed: 0))
        for await event in player.play(url: url, info: info) {
            guard !Task.isCancelled else { return }
            switch event {
            case .progress(let seconds):
                change(to: .playing(id, elapsed: min(seconds, TrackPreview<ID>.duration)))
            case .finished, .interrupted:
                change(to: .idle)
                return
            case .failed:
                fail()
                return
            }
        }
        // 다른 화면이 재생을 시작하면 이벤트 없이 스트림만 끝난다(COM-009-E).
        guard !Task.isCancelled else { return }
        change(to: .idle)
    }

    private func fail() {
        change(to: .idle)
        onUnavailable()
    }

    private func change(to next: TrackPreview<ID>) {
        guard next != preview else { return }
        preview = next
        onChange(next)
    }
}
