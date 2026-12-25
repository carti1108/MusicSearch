/// 단서 갈래(DIG-003-C). 크레딧 갈래는 출처를 정한 뒤에 더한다(#123).
public enum DiggingClue: CaseIterable, Hashable, Sendable {
    case artistAlbums
    case sampleSource

    /// 화면에 보이고 발견 경로에도 이 글자로 남긴다(DIG-005-A).
    public var title: String {
        switch self {
        case .artistAlbums: "이 아티스트의 다른 앨범"
        case .sampleSource: "샘플 원곡"
        }
    }
}
