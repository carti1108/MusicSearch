import SharedCommonDomain
import Testing

struct ArtworkURLTests {
    @Test(arguments: [
        ("https://is1-ssl.mzstatic.com/image/thumb/Music/a.jpg/100x100bb.jpg", "https://is1-ssl.mzstatic.com/image/thumb/Music/a.jpg/600x600bb.jpg"),
        ("https://is2-ssl.mzstatic.com/image/thumb/Music/b.png/60x60bb.png", "https://is2-ssl.mzstatic.com/image/thumb/Music/b.png/600x600bb.png"),
    ])
    func 아이튠즈작은커버주소일때_고해상도로바꾸면_600픽셀주소인지(url: String, expected: String) {
        // when / then
        #expect(ArtworkURL.highResolution(url) == expected)
    }

    @Test(arguments: [
        "https://i.scdn.co/image/ab67616d0000b273abc",
        "https://is1-ssl.mzstatic.com/image/thumb/Music/a.jpg/1000x1000bb.jpg",
        "https://is1-ssl.mzstatic.com/image/thumb/Music/a.jpg/600x600bb.jpg",
        "https://example.com/100x100bb.jpg",
    ])
    func 바꿀대상이아닌주소일때_고해상도로바꾸면_그대로인지(url: String) {
        // when / then
        #expect(ArtworkURL.highResolution(url) == url)
    }

    @Test func 주소가없을때_고해상도로바꾸면_nil인지() {
        // when / then
        #expect(ArtworkURL.highResolution(nil) == nil)
    }
}
