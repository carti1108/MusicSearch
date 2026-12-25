import SharedArchiveDomain
import SharedPresentation

/// 크레이트 화면 상태(DIG-004).
public struct CrateViewState: Equatable, Sendable {
    public var content: CrateContent
    /// 크레이트에서 빼지 못한 횟수. 늘 때마다 뷰가 알린다.
    public var removeFailureCount: Int
    public var preview: TrackPreview<CrateItemID>
    /// 미리듣기가 없는 곡을 누른 횟수. 늘 때마다 뷰가 경고 진동과 토스트를 띄운다(COM-009-F).
    public var previewUnavailableCount: Int

    public init(
        content: CrateContent = .loading,
        removeFailureCount: Int = 0,
        preview: TrackPreview<CrateItemID> = .idle,
        previewUnavailableCount: Int = 0
    ) {
        self.content = content
        self.removeFailureCount = removeFailureCount
        self.preview = preview
        self.previewUnavailableCount = previewUnavailableCount
    }
}

public enum CrateContent: Equatable, Sendable {
    case loading
    case failed
    /// 최근에 담은 순. 비어 있을 수 있다.
    case loaded([CrateEntry])
}
