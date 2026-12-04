import SharedInfrastructure
import Testing

@Suite("PercentEncoding")
struct PercentEncodingTests {
    @Test("비예약 문자는 그대로, 나머지는 UTF-8 바이트를 %XX로", arguments: [
        ("abc-XYZ_0.9~", "abc-XYZ_0.9~"),
        ("radio head", "radio%20head"),
        ("r&b", "r%26b"),
        ("a/b?c=d", "a%2Fb%3Fc%3Dd"),
        ("아이유", "%EC%95%84%EC%9D%B4%EC%9C%A0"),
        ("", ""),
    ])
    func encodes(input: String, expected: String) {
        #expect(percentEncoded(input) == expected)
    }
}
