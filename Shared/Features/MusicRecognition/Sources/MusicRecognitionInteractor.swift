import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureMusicRecognitionInterface
import SharedSearchDomain

/// 듣기 → 카탈로그 검색 → 기록할 곡 고르기(SRC-013). 인식 결과와 소리는 남기지 않는다.
final class MusicRecognitionInteractor: PresentableInteractor<any MusicRecognitionViewContract> {
    /// 한 번 듣는 시간 상한(SRC-013-C).
    static let listeningLimit: Duration = .seconds(15)

    private let musicRecognizer: any MusicRecognizer
    private let searchCatalogUseCase: any SearchCatalogUseCase
    private let fetchRecordIndexUseCase: any FetchArchiveRecordIndexUseCase
    private let sleeper: any Sleeper
    private weak var listener: (any MusicRecognitionListener)?
    private var viewState = MusicRecognitionViewState.ready
    /// 마지막으로 알아낸 곡. 검색만 실패했을 때 다시 듣지 않고 이 곡으로 검색한다(SRC-013-H).
    private var recognizedTrack: RecognizedTrack?
    /// 듣기 또는 검색.
    private var workTask: Task<Void, Never>?
    private var limitTask: Task<Void, Never>?

    init(
        presenter: any MusicRecognitionViewContract,
        musicRecognizer: any MusicRecognizer,
        searchCatalogUseCase: any SearchCatalogUseCase,
        fetchRecordIndexUseCase: any FetchArchiveRecordIndexUseCase,
        sleeper: any Sleeper,
        listener: any MusicRecognitionListener
    ) {
        self.musicRecognizer = musicRecognizer
        self.searchCatalogUseCase = searchCatalogUseCase
        self.fetchRecordIndexUseCase = fetchRecordIndexUseCase
        self.sleeper = sleeper
        self.listener = listener
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
        listen()
    }

    override func willResignActive() {
        presenter.onAction = nil
        stop()
    }

    private func handle(_ action: MusicRecognitionViewAction) {
        switch action {
        case .listenTapped:
            listen()
        case .cancelTapped:
            stop()
            render(.ready)
        case .retryTapped:
            if let recognizedTrack { searchAgain(recognizedTrack) } else { listen() }
        case .trackTapped(let id):
            select(id)
        case .closeTapped:
            listener?.didCloseMusicRecognition()
        }
    }

    private func stop() {
        workTask?.cancel()
        workTask = nil
        limitTask?.cancel()
        limitTask = nil
    }

    // MARK: - 듣기

    private func listen() {
        stop()
        recognizedTrack = nil
        render(.listening)
        workTask = try? task { [weak self] in await self?.recognize() }
        limitTask = try? task { [weak self] in await self?.stopListeningAtLimit() }
    }

    private func recognize() async {
        do throws(MusicRecognizerError) {
            let track = try await musicRecognizer.recognize()
            guard !Task.isCancelled else { return }
            limitTask?.cancel()
            recognizedTrack = track
            await search(track)
        } catch {
            guard !Task.isCancelled else { return }
            limitTask?.cancel()
            render(Self.state(after: error))
        }
    }

    /// 인식기가 스스로 끝내지 않아도 상한에서 멈추고 못 찾은 것으로 본다(SRC-013-C).
    private func stopListeningAtLimit() async {
        guard (try? await sleeper.sleep(for: Self.listeningLimit)) != nil, !Task.isCancelled else { return }
        workTask?.cancel()
        render(.failed(.notFound))
    }

    private static func state(after error: MusicRecognizerError) -> MusicRecognitionViewState {
        switch error {
        case .microphonePermissionDenied: .failed(.microphonePermissionDenied)
        case .notFound: .failed(.notFound)
        case .networkFailed: .failed(.networkFailed)
        case .cancelled: .ready
        }
    }

    // MARK: - 카탈로그 검색

    private func searchAgain(_ track: RecognizedTrack) {
        stop()
        workTask = try? task { [weak self] in await self?.search(track) }
    }

    /// 기록은 곡 하나를 남기는 일이라 앨범 결과는 쓰지 않는다(SRC-013-E).
    private func search(_ track: RecognizedTrack) async {
        render(.searching(track))
        do throws(MusicCatalogError) {
            let candidates = try await searchCatalogUseCase.execute(query: "\(track.title) \(track.artist)").tracks
            guard !Task.isCancelled else { return }
            render(candidates.isEmpty ? .failed(.notInCatalog(track)) : .found(track, candidates: candidates))
        } catch {
            guard !Task.isCancelled else { return }
            render(error == .cancelled ? .ready : .failed(.networkFailed))
        }
    }

    // MARK: - 고르기

    /// 같은 기록이 있으면 그 기록을, 없으면 미리 채운 새 기록을 연다(ARC-003-B). 색인을 못 읽으면 새 기록.
    private func select(_ id: CatalogID) {
        guard case .found(_, let candidates) = viewState, let track = candidates.first(where: { $0.id == id }) else { return }
        _ = try? task { [weak self] in
            guard let self else { return }
            if let existing = try? await fetchRecordIndexUseCase.execute().existing(ArchiveRecordKey(track: track)) {
                listener?.didSelectExistingRecord(existing)
            } else {
                listener?.didSelectTrack(track)
            }
        }
    }

    private func render(_ state: MusicRecognitionViewState) {
        viewState = state
        presenter.render(state)
    }
}
