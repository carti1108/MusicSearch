import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct ArchiveTagTests {
    @Test(arguments: [
        ("새벽", "#새벽"),
        ("##새벽", "#새벽"),
        (" 새벽 감성 ", "#새벽감성"),
        ("drive!@ 2026_v", "#drive2026_v"),
    ])
    func 입력을정규화하면_샵을하나붙이고공백과특수문자를지우는지(input: String, expected: String) {
        // when / then
        #expect(ArchiveTag.normalized(input) == expected)
    }

    @Test func 샵과특수문자만입력하면_태그로만들지않는지() {
        // when / then
        #expect(ArchiveTag.normalized("# !?") == nil)
    }

    @Test func 스물한자를입력하면_앞스무자만남기는지() {
        // when / then
        #expect(ArchiveTag.normalized(String(repeating: "가", count: 21)) == "#" + String(repeating: "가", count: 20))
    }

    @Test func 대소문자만다른태그가있을때_추가하면_처음표기를유지하고더하지않는지() {
        // given
        let tags = ["#Drive"]

        // when
        let result = ArchiveTag.adding("drive", to: tags)

        // then
        #expect(result == ["#Drive"])
    }

    @Test func 새태그를추가하면_정규화해서뒤에붙이는지() {
        // given
        let tags = ["#새벽"]

        // when
        let result = ArchiveTag.adding("드라이브 ", to: tags)

        // then
        #expect(result == ["#새벽", "#드라이브"])
    }

    @Test func 여러기록에태그가있을때_모으면_많이쓴순이고같으면이름순이며대소문자를합치는지() {
        // given
        let items = [
            makeItem(id: "1", tags: ["#Drive", "#새벽"]),
            makeItem(id: "2", tags: ["#drive"]),
            makeItem(id: "3", tags: ["#가을"]),
        ]

        // when
        let counts = ArchiveTag.counts(in: items)

        // then
        #expect(counts == [
            ArchiveTagCount(name: "#Drive", count: 2),
            ArchiveTagCount(name: "#가을", count: 1),
            ArchiveTagCount(name: "#새벽", count: 1),
        ])
    }
}
