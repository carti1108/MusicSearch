/// 단서 갈래(DIG-003-C). 크레딧 갈래는 출처를 정한 뒤에 더한다(#123).
public enum DiggingClue: Hashable, Sendable {
    case artistAlbums
    case sampleSource
    /// 장르 지도에서 고른 세부장르(MAP-002). 지도에서 시작할 때 이미 정해져 있어 고르는 갈래로는 보이지 않는다.
    case genre(String)

    /// 기록이나 크레이트의 곡에서 시작했을 때 고르는 갈래.
    public static let choices: [DiggingClue] = [.artistAlbums, .sampleSource]

    /// 화면에 보이고 발견 경로에도 이 글자로 남긴다(DIG-005-A).
    public var title: String {
        switch self {
        case .artistAlbums: "이 아티스트의 다른 앨범"
        case .sampleSource: "샘플 원곡"
        case .genre(let name): name
        }
    }
}
