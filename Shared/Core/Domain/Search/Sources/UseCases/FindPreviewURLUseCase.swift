/// iTunes ID가 없는 곡(크레이트 등)의 30초 미리듣기 주소를 제목·아티스트로 한 번 찾는다(COM-009-H).
@MainActor
public protocol FindPreviewURLUseCase: AnyObject {
    /// 제목·아티스트가 같은 곡의 주소. 같은 곡이 없거나, 주소가 없거나, 검색에 실패하면 nil(COM-009-F).
    func execute(title: String, artist: String) async -> String?
}
