import Foundation
import SharedCommonDomain
import SharedCrateDomain

/// 로컬 백엔드 dream-pop 크레이트(app=spotify) 응답에서 옮긴 예시 20곡.
enum GenreCrateExampleData {
    static let genre = CrateGenre(id: "dream-pop", displayName: "dream pop")

    private static let rows: [(id: String, title: String, artist: String, album: String?, image: String)] = [
    ("t1", "Try", "The xx", "Coexist", "https://i.scdn.co/image/ab67616d0000b27304c08e20ca41f804c7472e41"),
    ("t2", "Foreign Eye", "Drab Majesty", "Careless", "https://i.scdn.co/image/ab67616d0000b27302073c77c5342703da110c02"),
    ("t3", "Dorian", "Men I Trust", "Oncle Jazz", "https://i.scdn.co/image/ab67616d0000b273080a103172ab636cd50df7f0"),
    ("t4", "Everything Is Sentimental", "Drab Majesty", "Careless", "https://i.scdn.co/image/ab67616d0000b27302073c77c5342703da110c02"),
    ("t5", "Bubblegum", "Cigarettes After Sex", "Bubblegum", "https://i.scdn.co/image/ab67616d0000b273f00e7eae8e4ed688e17fc118"),
    ("t6", "The Bug", "Crumb", "AMAMA", "https://i.scdn.co/image/ab67616d0000b273bb3e501c722092adc923cff8"),
    ("t7", "Shine", "Julee Cruise", "The Art of Being a Girl", "https://i.scdn.co/image/ab67616d0000b2733a3e080eac7293201a208fdc"),
    ("t8", "Breadwinner", "Widowspeak", "Plum", "https://i.scdn.co/image/ab67616d0000b273ac68a153e6441e162c15990f"),
    ("t9", "Little Girl", "Japanese Breakfast", "For Melancholy Brunettes (& sad women)", "https://i.scdn.co/image/ab67616d0000b273f4bc7e73c7144849aeab3f0c"),
    ("t10", "Twilight At Carbon Lake", "Deerhunter", "Microcastle", "https://i.scdn.co/image/ab67616d0000b2735d3a854ada88576120bf2ffd"),
    ("t11", "Retreat!", "Crumb", "Ice Melt", "https://i.scdn.co/image/ab67616d0000b273deac4655e6e52b549c6bf3cb"),
    ("t12", "prayer remembered", "Slowdive", "everything is alive", "https://i.scdn.co/image/ab67616d0000b2733b6a88b20e8c4dbbc013b25a"),
    ("t13", "RAMEN", "Oohyo", "Far From the Madding City", "https://i.scdn.co/image/ab67616d0000b273c4cb20d78cfff411791824b7"),
    ("t14", "Magic Mountain", "Japanese Breakfast", "For Melancholy Brunettes (& sad women)", "https://i.scdn.co/image/ab67616d0000b273f4bc7e73c7144849aeab3f0c"),
    ("t15", "Made of Air", "Grouper", "Ruins", "https://i.scdn.co/image/ab67616d0000b273763effbf66f2511b6f850de6"),
    ("t16", "Greater Power", "Chapterhouse", "Blood Music", "https://i.scdn.co/image/ab67616d0000b273f02f26651f3058f0f7430a28"),
    ("t17", "gold", "wave to earth", "wave 0.01", "https://i.scdn.co/image/ab67616d0000b2735082d980a6ca101771609794"),
    ("t18", "50mg", "Panda Bear", "Sinister Grift", "https://i.scdn.co/image/ab67616d0000b27319757748948360872bd77a95"),
    ("t19", "Mr. Tough", "Yo La Tengo", "I Am Not Afraid Of You And I Will Beat Your Ass", "https://i.scdn.co/image/ab67616d0000b2734e10a15da1b054ce67fe6526"),
    ("t20", "I’ve Gotta Stop", "Mazzy Star", "Seasons of Your Day", "https://i.scdn.co/image/ab67616d0000b273696bceaee71bf3637f1f6c9d"),
    ]

    /// `withoutSomeCovers`면 세 곡마다 하나씩 커버를 지운다. 커버가 비는 실제 응답을 흉내 낸다.
    static func tracks(withoutSomeCovers: Bool) -> [CrateTrack] {
        rows.enumerated().map { index, row in
            let image = withoutSomeCovers && index % 3 == 0 ? nil : row.image
            return CrateTrack(
                id: row.id, title: row.title, artist: row.artist, imageURL: image, albumTitle: row.album,
                link: searchLink(title: row.title, artist: row.artist)
            )
        }
    }

    /// 예시는 Spotify 검색 링크로 연다. 실제 응답은 곡 딥링크를 준다.
    private static func searchLink(title: String, artist: String) -> TrackLink? {
        let query = "\(title) \(artist)".addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""
        return TrackLink(url: "https://open.spotify.com/search/\(query)", kind: .search)
    }
}
