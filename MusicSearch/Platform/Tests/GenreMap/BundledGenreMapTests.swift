import Foundation
import IOSPlatform
import SharedGenreMapDomain
import Testing

/// 앱에 넣은 장르 맵(MAP-001 내장 정적 번들).
final class BundledGenreMapTests {
    @Test func 내장파일을읽으면_세부장르가있는지() {
        #expect(!BundledGenreMap.nodes().isEmpty)
    }

    @Test func 내장파일을읽으면_세부장르ID가겹치지않는지() {
        // given / when
        let ids = BundledGenreMap.nodes().map(\.id)

        // then
        #expect(Set(ids).count == ids.count)
    }

    @Test func 내장파일을읽으면_좌표가정규화범위인지() {
        // given / when
        let nodes = BundledGenreMap.nodes()

        // then
        #expect(nodes.allSatisfy { (-1...1).contains($0.x) && (-1...1).contains($0.y) })
    }

    @Test func 파일이없을때_읽으면_빈목록인지() {
        #expect(BundledGenreMap.nodes(from: nil).isEmpty)
    }

    @Test func 파일이깨졌을때_읽으면_빈목록인지() {
        #expect(BundledGenreMap.nodes(from: Data("{".utf8)).isEmpty)
    }
}
