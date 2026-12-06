import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureArchiveFolder
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveFolderTesting
import SharedPresentationTesting
import SharedTimeTesting
import Testing

private let folder = FolderItem(title: "shoegaze", subtitle: "2 곡", type: .genre(id: "shoegaze"))

/// 스마트 폴더 화면(ARC-006).
@MainActor
final class ArchiveFolderInteractorTests {
    private let views = FakeArchiveFolderViewFactory()
    private let listener = FakeArchiveFolderListener()
    private let parent = TestParentRouter()
    private let repository = InMemoryArchiveRepository(items: [
        makeItem(id: "1", genreIDs: ["shoegaze"], rating: 5, listenDate: utc(2026, 3, 1)),
        makeItem(id: "2", genreIDs: ["shoegaze"], rating: 4, listenDate: utc(2026, 4, 1)),
    ])
    private var router: (any ArchiveFolderRouting)?

    private var view: FakeArchiveFolderView { views.views[0] }

    init() {
        let useCase = FetchSmartFoldersUseCaseImpl(repository: repository, calendar: FixedOffsetArchiveCalendar(offsetSeconds: 9 * 3_600))
        let router = ArchiveFolderBuilder(dependency: FakeArchiveFolderDependency(fetchSmartFoldersUseCase: useCase), viewFactory: views)
            .build(listener: listener)
        parent.attach(router)
        self.router = router
    }

    @Test func 화면을그린뒤기록이추가됐을때_refresh하면_폴더건수를다시그리는지() async throws {
        // given
        view.onAction?(.appeared)
        await runCurrent()
        try await repository.add(makeItem(id: "3", genreIDs: ["shoegaze"], rating: 5, listenDate: utc(2026, 4, 2)))

        // when
        router?.refresh()
        await runCurrent()

        // then
        #expect(view.state?.folders?.genre == [FolderItem(title: "shoegaze", subtitle: "3 곡", type: .genre(id: "shoegaze"))])
    }

    @Test func 항목이있을때_화면이나타나면_탭별스마트폴더를그리는지() async {
        // given / when
        view.onAction?(.appeared)
        await runCurrent()

        // then
        #expect(view.state == ArchiveFolderViewState(folders: SmartFolders(
            releaseYear: [],
            listenYear: [FolderItem(title: "2026년 청취", subtitle: "2 곡", type: .listenYear(2026))],
            genre: [folder],
            rating: [
                FolderItem(title: "★★★★★", subtitle: "1 곡", type: .rating(5)),
                FolderItem(title: "★★★★☆", subtitle: "1 곡", type: .rating(4)),
            ]
        )))
    }

    @Test func 폴더가보일때_폴더를누르면_리스너에그폴더를알리는지() async {
        // given
        view.onAction?(.appeared)
        await runCurrent()

        // when
        view.onAction?(.folderTapped(folder.type))

        // then
        #expect(listener.selectedFolders == [folder])
    }

    @Test func 닫기를누르면_리스너에닫기를알리는지() {
        // given / when
        view.onAction?(.closeTapped)

        // then
        #expect(listener.closeCount == 1)
    }
}
