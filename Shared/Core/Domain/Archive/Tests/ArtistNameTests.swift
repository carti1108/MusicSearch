import SharedArchiveDomain
import Testing

struct ArtistNameTests {
    @Test func 피처링표기가있을때_나누면_참여아티스트마다하나씩나오는지() {
        // when
        let names = ["A feat. B", "A ft. B", "A Featuring B", "A (feat. B)"].map(ArtistName.split)

        // then
        #expect(names.allSatisfy { $0 == ["A", "B"] })
    }

    @Test func 쉼표로이은이름일때_나누면_각각나오는지() {
        // when
        let names = ArtistName.split("A, B, C")

        // then
        #expect(names == ["A", "B", "C"])
    }

    @Test func 앤드나엑스로이은팀이름일때_나누면_하나로남는지() {
        // when
        let names = ["Simon & Garfunkel", "Silk Sonic x Bruno", "Hall and Oates"].map(ArtistName.split)

        // then
        #expect(names == [["Simon & Garfunkel"], ["Silk Sonic x Bruno"], ["Hall and Oates"]])
    }

    @Test func 빈이름일때_나누면_아무것도없는지() {
        // when / then
        #expect(ArtistName.split("   ").isEmpty)
    }

    @Test func 대소문자와공백만다를때_키는_같은지() {
        // when
        let keys = ["  The  Beatles ", "the beatles", "THE BEATLES"].map(ArtistName.key)

        // then
        #expect(Set(keys).count == 1)
    }
}
