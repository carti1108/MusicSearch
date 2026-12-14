/// 지도에 쓰는 대분류 이름(MAP-001). 서버는 대분류 id만 준다. 표에 없는 id는 대문자로 쓴다.
public enum GenreCategoryName {
    private static let names: [String: String] = [
        "pop": "POP", "ballad": "BALLAD", "rock": "ROCK", "indie": "INDIE", "metal": "METAL",
        "hiphop": "HIP-HOP", "rnb": "R&B", "soul-funk": "SOUL·FUNK", "electronic": "ELECTRONIC",
        "dance": "DANCE", "jazz": "JAZZ", "blues": "BLUES", "classical": "CLASSICAL",
        "folk-acoustic": "FOLK·ACOUSTIC", "country": "COUNTRY", "latin": "LATIN", "reggae": "REGGAE",
        "ost": "OST", "ambient": "AMBIENT", "world": "WORLD", "religious": "RELIGIOUS",
    ]

    public static func displayName(for categoryID: String) -> String {
        names[categoryID] ?? categoryID.uppercased()
    }
}
