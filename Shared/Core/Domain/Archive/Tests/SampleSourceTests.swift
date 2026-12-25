import SharedArchiveDomain
import Testing

/// 샘플 원곡(DIG-007).
struct SampleSourceTests {
    @Test(arguments: [("", ""), (" ", "\n")])
    func 아티스트와곡제목이모두비면_샘플원곡이없는지(artist: String, title: String) {
        // when / then
        #expect(SampleSource(artist: artist, title: title) == nil)
    }

    @Test func 한칸만적으면_적은칸만담는지() {
        // given / when
        let source = SampleSource(artist: "", title: "Funky Drummer")

        // then
        #expect(source?.artist == "")
        #expect(source?.title == "Funky Drummer")
    }

    @Test func 앞뒤에공백이있으면_빼고담는지() {
        // given / when
        let source = SampleSource(artist: " James Brown ", title: "Funky Drummer\n")

        // then
        #expect(source?.artist == "James Brown")
        #expect(source?.title == "Funky Drummer")
    }
}
