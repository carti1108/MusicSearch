/// 커버 이미지 주소 보정.
public enum ArtworkURL {
    /// iTunes 커버 주소에서 요청하는 크기. 이 값보다 작은 크기만 올린다.
    public static let highResolutionSide = 600

    private static let appleImageHost = ".mzstatic.com/"
    private static let sizeSuffix = "bb"

    /// iTunes 커버(`…mzstatic.com/…/100x100bb.jpg`)를 600×600으로 바꾼다. 다른 주소나 이미 큰 크기는 그대로 둔다.
    public static func highResolution(_ url: String?) -> String? {
        guard let url, url.contains(appleImageHost),
              let slash = url.lastIndex(of: "/") else { return url }
        let fileName = url[url.index(after: slash)...]
        guard let dot = fileName.lastIndex(of: "."),
              fileName[..<dot].hasSuffix(sizeSuffix) else { return url }
        let size = fileName[..<dot].dropLast(sizeSuffix.count).split(separator: "x")
        guard size.count == 2,
              let width = Int(size[0]), let height = Int(size[1]),
              max(width, height) < highResolutionSide else { return url }
        let side = String(highResolutionSide)
        return url[...slash] + side + "x" + side + sizeSuffix + fileName[dot...]
    }
}
