import SharedArchiveDomain
import Testing

struct ChecklistTests {
    @Test func 처음목록일때_기본항목이인트로1분까지끝까지순인지() {
        // when / then
        #expect(Checklist.standard.items.map(\.name) == ["인트로", "1분까지", "끝까지"])
        #expect(Checklist.standard.items.map(\.id) == [.intro, .untilOneMinute, .untilEnd])
    }

    @Test func 앞뒤공백이있는이름을_추가하면_공백을빼고맨뒤에붙이는지() throws {
        // given
        let checklist = Checklist.standard

        // when
        let result = try checklist.adding(name: "  팝적인 사운드 ", id: ChecklistItemID("pop"))

        // then
        #expect(result.items.last == ChecklistItem(id: ChecklistItemID("pop"), name: "팝적인 사운드"))
        #expect(result.items.count == 4)
    }

    @Test func 공백뿐인이름을_추가하면_빈이름오류인지() {
        // given / when / then
        #expect(throws: ChecklistError.emptyName) {
            try Checklist.standard.adding(name: "   ", id: ChecklistItemID("x"))
        }
    }

    @Test func 공백을뺀길이가20자인이름을_추가하면_받아들이는지() throws {
        // given
        let name = String(repeating: "가", count: 20)

        // when
        let result = try Checklist(items: []).adding(name: " \(name) ", id: ChecklistItemID("x"))

        // then
        #expect(result.items.map(\.name) == [name])
    }

    @Test func 공백을뺀길이가21자인이름을_추가하면_너무긴이름오류인지() {
        // given
        let name = String(repeating: "가", count: 21)

        // when / then
        #expect(throws: ChecklistError.nameTooLong) {
            try Checklist(items: []).adding(name: name, id: ChecklistItemID("x"))
        }
    }

    @Test func 대소문자와공백만다른이름이있을때_추가하면_중복오류인지() throws {
        // given
        let checklist = try Checklist(items: []).adding(name: "Pop Sound", id: ChecklistItemID("a"))

        // when / then
        #expect(throws: ChecklistError.duplicateName) {
            try checklist.adding(name: "popsound", id: ChecklistItemID("b"))
        }
    }

    @Test func 항목이름을바꾸면_ID와순서는그대로인지() throws {
        // given
        let checklist = Checklist.standard

        // when
        let result = try checklist.renaming(.intro, to: "도입부")

        // then
        #expect(result.items.map(\.name) == ["도입부", "1분까지", "끝까지"])
        #expect(result.items.first?.id == .intro)
    }

    @Test func 자기이름의대소문자만바꾸면_중복으로보지않는지() throws {
        // given
        let checklist = try Checklist(items: []).adding(name: "pop", id: ChecklistItemID("a"))

        // when
        let result = try checklist.renaming(ChecklistItemID("a"), to: "Pop")

        // then
        #expect(result.items.map(\.name) == ["Pop"])
    }

    @Test func 다른항목과같은이름으로_바꾸면_중복오류인지() {
        // given / when / then
        #expect(throws: ChecklistError.duplicateName) {
            try Checklist.standard.renaming(.intro, to: "끝까지")
        }
    }

    @Test func 첫항목을맨뒤로_옮기면_순서가바뀌는지() {
        // given / when
        let result = Checklist.standard.moving(from: 0, to: 2)

        // then
        #expect(result.items.map(\.id) == [.untilOneMinute, .untilEnd, .intro])
    }

    @Test func 범위를벗어난위치로_옮기면_그대로인지() {
        // given / when
        let result = Checklist.standard.moving(from: 5, to: 0)

        // then
        #expect(result == Checklist.standard)
    }

    @Test func 항목을지우면_목록에서빠지는지() {
        // given / when
        let result = Checklist.standard.removing(.untilOneMinute)

        // then
        #expect(result.items.map(\.id) == [.intro, .untilEnd])
    }

    @Test func 목록에없는체크ID가섞였을때_거르면_목록에있는ID만남는지() {
        // given
        let ids: Set<ChecklistItemID> = [.intro, ChecklistItemID("deleted")]

        // when
        let result = Checklist.standard.keepingKnown(ids)

        // then
        #expect(result == [.intro])
    }
}
