/// 기록의 `platformIDs`에 곡·앨범 ID 말고 다른 ID를 넣을 때 쓰는 키.
public enum PlatformIDKey {
    /// 연결한 외부 발매 ID(DIG-006-E). `itunes`·`spotify` 키는 듣기 링크(ARC-023)와 내보내기(ARC-011)가
    /// 곡 ID로 읽으므로, 발매 ID를 그 키에 넣으면 곡 기록의 링크가 깨진다.
    public static func release(provider: String) -> String {
        "\(provider).release"
    }
}
