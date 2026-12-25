import SharedArchiveData
import SharedArchiveDomain
import SharedCommonDomain
import SharedGenreMapDomain
import SharedNetworkInfrastructure
import SharedSearchDomain
import SharedTimeInfrastructure

/// 플랫폼이 구현해 넘기는 포트 묶음. 나머지 구현은 `AppRoot`가 이 포트로 만든다.
@MainActor
public struct AppEnvironment {
    /// 기록을 담는 기기 저장소.
    public let archiveLocalDataSource: any ArchiveLocalDataSource
    /// 크레이트를 담는 기기 저장소(DIG-004). 아카이브 기록과 섞지 않는다.
    public let crateLocalDataSource: any CrateLocalDataSource
    /// 백엔드(BFF) 주소를 붙이는 전송.
    public let backendTransport: any HTTPTransport
    /// `https://itunes.apple.com`을 붙이는 전송.
    public let iTunesTransport: any HTTPTransport
    /// iTunes 검색 `country` 값(ARC-010).
    public let deviceRegion: String
    public let genreMapCache: any GenreMapCache
    /// 서버와 캐시가 모두 없을 때 쓰는 앱 내장 장르 맵(MAP-001).
    public let bundledGenreMapNodes: [GenreMapNode]
    public let musicAppPreference: any MusicAppPreference
    /// 화면 모드(SET-003).
    public let appearancePreference: any AppearancePreference
    /// 아카이브 홈 보기 방식 저장(ARC-021).
    public let archiveDisplayPreference: any ArchiveDisplayPreference
    public let checklistPreference: any ChecklistPreference
    public let archiveCalendar: any ArchiveCalendar
    public let archiveItemIDGenerator: any ArchiveItemIDGenerator
    /// 내보내기가 플레이리스트를 만드는 음악 앱(ARC-011).
    public let musicPlaylistService: any MusicPlaylistService
    public let checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase
    public let authorizeMusicUseCase: any AuthorizeMusicUseCase
    /// 설정 화면의 계정 연결 해제와 닉네임(SET-001).
    public let disconnectMusicUseCase: any DisconnectMusicUseCase
    public let fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase
    /// 30초 미리듣기 재생기(COM-009). 앱 전체가 하나를 같이 쓴다.
    public let audioPreviewPlayer: any AudioPreviewPlayer
    /// 주변 음악 인식기(#72). 없는 플랫폼은 nil이고, 그때는 인식 버튼을 보이지 않는다(SRC-013-B).
    public let musicRecognizer: (any MusicRecognizer)?
    public let sleeper: any Sleeper

    public init(
        archiveLocalDataSource: any ArchiveLocalDataSource,
        crateLocalDataSource: any CrateLocalDataSource,
        backendTransport: any HTTPTransport,
        iTunesTransport: any HTTPTransport,
        deviceRegion: String,
        genreMapCache: any GenreMapCache,
        bundledGenreMapNodes: [GenreMapNode],
        musicAppPreference: any MusicAppPreference,
        appearancePreference: any AppearancePreference,
        archiveDisplayPreference: any ArchiveDisplayPreference,
        checklistPreference: any ChecklistPreference,
        archiveCalendar: any ArchiveCalendar,
        archiveItemIDGenerator: any ArchiveItemIDGenerator,
        musicPlaylistService: any MusicPlaylistService,
        checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase,
        authorizeMusicUseCase: any AuthorizeMusicUseCase,
        disconnectMusicUseCase: any DisconnectMusicUseCase,
        fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase,
        audioPreviewPlayer: any AudioPreviewPlayer,
        musicRecognizer: (any MusicRecognizer)?,
        sleeper: any Sleeper = TaskSleeper()
    ) {
        self.archiveLocalDataSource = archiveLocalDataSource
        self.crateLocalDataSource = crateLocalDataSource
        self.backendTransport = backendTransport
        self.iTunesTransport = iTunesTransport
        self.deviceRegion = deviceRegion
        self.genreMapCache = genreMapCache
        self.bundledGenreMapNodes = bundledGenreMapNodes
        self.musicAppPreference = musicAppPreference
        self.appearancePreference = appearancePreference
        self.archiveDisplayPreference = archiveDisplayPreference
        self.checklistPreference = checklistPreference
        self.archiveCalendar = archiveCalendar
        self.archiveItemIDGenerator = archiveItemIDGenerator
        self.musicPlaylistService = musicPlaylistService
        self.checkMusicAuthorizationUseCase = checkMusicAuthorizationUseCase
        self.authorizeMusicUseCase = authorizeMusicUseCase
        self.disconnectMusicUseCase = disconnectMusicUseCase
        self.fetchMusicAccountNameUseCase = fetchMusicAccountNameUseCase
        self.audioPreviewPlayer = audioPreviewPlayer
        self.musicRecognizer = musicRecognizer
        self.sleeper = sleeper
    }
}
