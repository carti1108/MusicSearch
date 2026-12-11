import RIBs
import SharedCrateDomain

@MainActor
public protocol GenreCrateBuildable: Buildable {
    /// `recordedTracks`: 아카이브에 곡으로 기록한 곡. 크레이트에서 뺀다(MAP-002, 내 영역 크레이트).
    func build(listener: any GenreCrateListener, genre: CrateGenre, excluding recordedTracks: Set<RecordedTrack>) -> any ViewableRouting
}
