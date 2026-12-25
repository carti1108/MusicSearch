import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface

extension ArchiveItemDraft {
    /// 여는 방식에 맞는 첫 기록 값. 새 기록의 청취일은 지금이다.
    static func starting(_ start: ArchiveEditorStart, calendar: any ArchiveCalendar) -> ArchiveItemDraft {
        switch start {
        case .new:
            return .new(listenDate: calendar.now())
        case .edit(let item):
            return ArchiveItemDraft(editing: item, calendar: calendar)
        case .prefilled(let prefill):
            var draft = ArchiveItemDraft.new(listenDate: calendar.now())
            draft.kind = prefill.kind
            draft.title = prefill.title
            draft.artist = prefill.artist
            draft.albumTitle = prefill.albumTitle
            draft.artworkURL = prefill.artworkURL
            draft.genreIDs = [prefill.genreID]
            return draft
        case .searchedTrack(let track):
            var draft = ArchiveItemDraft.new(listenDate: calendar.now())
            draft.fill(from: track)
            return draft
        case .searchedAlbum(let album):
            var draft = ArchiveItemDraft.new(listenDate: calendar.now())
            draft.fill(from: album)
            return draft
        case .crateItem(let item):
            var draft = ArchiveItemDraft.new(listenDate: calendar.now())
            draft.fill(from: item)
            return draft
        }
    }
}
