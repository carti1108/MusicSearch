@MainActor
public protocol SearchViewFactory: AnyObject {
    func makeSearchView() -> any SearchViewContract
}
