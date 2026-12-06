import SharedNetworkInfrastructure
import Testing

struct PercentEncodingTests {
    @Test(arguments: [
        ("abc-XYZ_0.9~", "abc-XYZ_0.9~"),
        ("radio head", "radio%20head"),
        ("r&b", "r%26b"),
        ("a/b?c=d", "a%2Fb%3Fc%3Dd"),
        ("아이유", "%EC%95%84%EC%9D%B4%EC%9C%A0"),
        ("", ""),
    ])
    func 문자열을인코딩하면_비예약문자밖의글자만UTF8바이트의퍼센트XX로바꾸는지(input: String, expected: String) {
        // when / then
        #expect(percentEncoded(input) == expected)
    }
}
