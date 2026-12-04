import SharedInfrastructure
import Testing

@Suite("HTTPRequest")
struct HTTPRequestTests {
    @Test("헤더를 바꾸면 새 요청을 돌려주고 원본은 그대로 둔다")
    func settingHeaderReturnsNewRequest() {
        // Given
        let original = HTTPRequest(method: .get, path: "/api/v1/genres/map")

        // When
        let updated = original.setting(header: "Accept", to: "application/json")

        // Then
        #expect(updated.headers == ["Accept": "application/json"])
        #expect(updated.method == .get)
        #expect(updated.path == "/api/v1/genres/map")
        #expect(original.headers.isEmpty)
    }

    @Test("같은 이름의 헤더는 덮어쓴다")
    func settingExistingHeaderOverwrites() {
        // Given
        let original = HTTPRequest(method: .post, path: "/x", headers: ["Content-Type": "text/plain"], body: "{}")

        // When
        let updated = original.setting(header: "Content-Type", to: "application/json")

        // Then
        #expect(updated.headers == ["Content-Type": "application/json"])
        #expect(updated.body == "{}")
    }
}
