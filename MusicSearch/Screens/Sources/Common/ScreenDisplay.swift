import Foundation
import MSDesignSystem
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveFolderDetailInterface

extension ArchiveItem {
    /// 목록 행의 둘째 줄: 아티스트, 앨범 이름이 있으면 함께.
    public var subtitleText: String {
        guard let albumTitle, !albumTitle.isEmpty else { return artist }
        return "\(artist) · \(albumTitle)"
    }

    public var ratingText: String {
        String(format: "★ %.1f", rating)
    }

    /// 예전에 100px iTunes 주소로 저장된 기록도 600px로 받는다.
    var artworkSource: DSArtworkSource {
        if let coverImage { return .data(Data(coverImage)) }
        return .remote(ArtworkURL.highResolution(artworkURL).flatMap(URL.init(string:)))
    }
}

extension ArchiveExportState {
    /// 내보내는 중일 때만 진행 건수를 보인다(ARC-013).
    public var progressText: String? {
        guard case let .exporting(progress) = self else { return nil }
        return "내보내는 중 \(progress.currentCount)/\(progress.totalCount)"
    }
}

/// 스마트 폴더 탭(ARC-006).
public enum FolderTab: CaseIterable, Hashable, Sendable {
    case releaseYear
    case listenYear
    case genre
    case rating
    /// 태그별 폴더(ARC-017-D).
    case tag

    public var title: String {
        switch self {
        case .releaseYear: "발매연도"
        case .listenYear: "청취연도"
        case .genre: "장르별"
        case .rating: "별점별"
        case .tag: "태그별"
        }
    }

    public func folders(in folders: SmartFolders) -> [FolderItem] {
        switch self {
        case .releaseYear: folders.releaseYear
        case .listenYear: folders.listenYear
        case .genre: folders.genre
        case .rating: folders.rating
        case .tag: folders.tag
        }
    }
}

/// 곡 전개 평가 3요소(ARC-002). 화면 입력은 보류(2026-12-10)라 지금은 필터 조건·테스트만 쓴다.
public enum ProgressionPart: CaseIterable, Hashable, Sendable {
    case intro
    case goodUntilMiddle
    case goodUntilEnd

    public var title: String {
        switch self {
        case .intro: "인트로가 좋음"
        case .goodUntilMiddle: "중반까지 좋음"
        case .goodUntilEnd: "끝까지 좋음"
        }
    }

    func isOn(in progression: TrackProgression) -> Bool {
        switch self {
        case .intro: progression.isIntroGood
        case .goodUntilMiddle: progression.isGoodUntilMiddle
        case .goodUntilEnd: progression.isGoodUntilEnd
        }
    }

    func setting(_ isOn: Bool, in progression: TrackProgression) -> TrackProgression {
        TrackProgression(
            isIntroGood: self == .intro ? isOn : progression.isIntroGood,
            isGoodUntilMiddle: self == .goodUntilMiddle ? isOn : progression.isGoodUntilMiddle,
            isGoodUntilEnd: self == .goodUntilEnd ? isOn : progression.isGoodUntilEnd
        )
    }
}

extension ArchiveListFilter {
    public func with(kind: ArchiveFilter) -> ArchiveListFilter {
        ArchiveListFilter(
            kind: kind, genreIDs: genreIDs, tags: tags, requiresIntroGood: requiresIntroGood,
            requiresGoodUntilMiddle: requiresGoodUntilMiddle, requiresGoodUntilEnd: requiresGoodUntilEnd
        )
    }

    public func with(progression part: ProgressionPart, isOn: Bool) -> ArchiveListFilter {
        ArchiveListFilter(
            kind: kind, genreIDs: genreIDs, tags: tags,
            requiresIntroGood: part == .intro ? isOn : requiresIntroGood,
            requiresGoodUntilMiddle: part == .goodUntilMiddle ? isOn : requiresGoodUntilMiddle,
            requiresGoodUntilEnd: part == .goodUntilEnd ? isOn : requiresGoodUntilEnd
        )
    }

    func requires(_ part: ProgressionPart) -> Bool {
        switch part {
        case .intro: requiresIntroGood
        case .goodUntilMiddle: requiresGoodUntilMiddle
        case .goodUntilEnd: requiresGoodUntilEnd
        }
    }
}

extension ArchiveFilter {
    var title: String {
        switch self {
        case .all: "전체"
        case .album: "앨범"
        case .track: "곡"
        }
    }
}

extension Timestamp {
    var date: Date { Date(timeIntervalSince1970: secondsSince1970) }

    init(date: Date) {
        self.init(secondsSince1970: date.timeIntervalSince1970)
    }
}
