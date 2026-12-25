import SharedArchiveDomain

/// 크레이트 화면 글자(DIG-004).
enum CrateDisplay {
    static let title = "크레이트"
    static let emptyTitle = "크레이트가 비어 있어요"
    static let emptyMessage = "디깅하다 마음에 든 곡을 담아 두세요."
    static let loadFailedTitle = "크레이트를 불러오지 못했어요"
    static let retryTitle = "다시 시도"
    static let recordTitle = "기록하기"
    static let digTitle = "여기서 디깅"
    static let removeTitle = "빼기"
    static let recordedTitle = "기록됨"
    static let removeFailureMessage = "크레이트에서 빼지 못했어요"
    static let previewUnavailableMessage = "미리듣기를 지원하지 않는 곡입니다"

    static func subtitle(_ track: CrateTrack) -> String {
        [track.artist, track.albumTitle].compactMap(\.self).joined(separator: " · ")
    }
}
