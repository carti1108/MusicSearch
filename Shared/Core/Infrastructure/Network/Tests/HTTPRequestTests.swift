import SharedNetworkInfrastructure
import Testing

struct HTTPRequestTests {
    @Test func 헤더없는요청이있을때_헤더를바꾸면_새요청을돌려주고원본은그대로인지() {
        // given
        let original = HTTPRequest(method: .get, path: "/api/v1/genres/map")

        // when
        let updated = original.setting(header: "Accept", to: "application/json")

        // then
        #expect(updated.headers == ["Accept": "application/json"])
        #expect(updated.method == .get)
        #expect(updated.path == "/api/v1/genres/map")
        #expect(original.headers.isEmpty)
    }

    @Test func 같은이름의헤더가있을때_헤더를바꾸면_덮어쓰는지() {
        // given
        let original = HTTPRequest(method: .post, path: "/x", headers: ["Content-Type": "text/plain"], body: "{}")

        // when
        let updated = original.setting(header: "Content-Type", to: "application/json")

        // then
        #expect(updated.headers == ["Content-Type": "application/json"])
        #expect(updated.body == "{}")
    }
}
