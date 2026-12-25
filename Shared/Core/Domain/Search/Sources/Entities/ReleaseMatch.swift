/// 기록에 맞는 외부 발매를 찾은 결과(DIG-006).
public enum ReleaseMatch: Equatable, Sendable {
    /// 아티스트와 앨범 이름이 같은 발매가 하나뿐이다. 묻지 않고 연결한다(DIG-006-C).
    case confirmed(CatalogAlbum)
    /// 하나로 정할 수 없다. 사용자가 고른다(DIG-006-D).
    case candidates([CatalogAlbum])
    /// 후보가 없다. 오류가 아니다(DIG-006-F).
    case notFound
}
