import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain

@MainActor
public protocol MusicRecognitionDependency: Dependency {
    var musicRecognizer: any MusicRecognizer { get }
    /// 인식한 제목·아티스트로 곡 후보를 찾는다.
    var searchCatalogUseCase: any SearchCatalogUseCase { get }
    /// 고른 곡이 이미 아카이브에 있는지 가린다(ARC-003).
    var fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase { get }
    /// 듣는 시간 상한을 잰다(SRC-013-C).
    var sleeper: any Sleeper { get }
}
