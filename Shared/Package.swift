// swift-tools-version: 6.0
import PackageDescription

// 플랫폼 공용 패키지(ADR-0016). 모듈 구조는 apple-dev:microfeature-clean-architecture를 따른다(ADR-0019).
//   App/                                   조립(Composition Root)
//   Features/<화면>/{Interface,Sources,Testing,Tests}   Presentation. 화면 하나 = µFeature 하나
//   Core/{Domain,Data,Infrastructure,Testing}/<영역>     클린 아키텍처 계층, 그 안에서 업무 영역·기술 단위
// 레거시 iOS 앱 모듈과 이름이 겹치지 않도록 모든 타깃에 `Shared` 접두어를 붙인다.
// Foundation은 Infrastructure 계층에서만 import한다.

let ribs: Target.Dependency = .product(name: "RIBs", package: "carti-RIBs-Swift")

let commonDomain: Target.Dependency = "SharedCommonDomain"
let networkInfrastructure: Target.Dependency = "SharedNetworkInfrastructure"
let backendInfrastructure: Target.Dependency = "SharedBackendInfrastructure"
let networkTesting: Target.Dependency = "SharedNetworkTesting"
let timeTesting: Target.Dependency = "SharedTimeTesting"
let presentation: Target.Dependency = "SharedPresentation"
let presentationTesting: Target.Dependency = "SharedPresentationTesting"

/// 업무 영역 하나의 Core 타깃(Domain·Data·Infrastructure·Testing). `hasData`가 거짓이면 Data·Infrastructure를 만들지 않는다.
struct Area {
    let name: String
    var domainDependencies: [Target.Dependency] = []
    var hasDomainTests = false
    var domainTestDependencies: [Target.Dependency] = []
    var hasData = true

    var domain: String { "Shared\(name)Domain" }
    var data: String { "Shared\(name)Data" }
    var infrastructure: String { "Shared\(name)Infrastructure" }
    var testing: String { "Shared\(name)Testing" }

    var libraryNames: [String] { [domain, testing] + (hasData ? [data, infrastructure] : []) }

    var targets: [Target] {
        var targets: [Target] = [
            .target(name: domain, dependencies: [commonDomain] + domainDependencies, path: "Core/Domain/\(name)/Sources"),
            // 대역은 영역마다 한 모듈에 둔다. DataSource 대역도 담으므로 Data를 안다.
            .target(
                name: testing,
                dependencies: [commonDomain, .target(name: domain)] + (hasData ? [.target(name: data)] : []),
                path: "Core/Testing/\(name)/Sources"
            ),
        ]
        if hasDomainTests {
            targets.append(.testTarget(
                name: "\(domain)Tests",
                dependencies: [commonDomain, .target(name: domain), .target(name: testing)] + domainTestDependencies,
                path: "Core/Domain/\(name)/Tests"
            ))
        }
        if hasData {
            // Data는 Infrastructure를 모른다. DataSource 프로토콜을 Data가 선언하고 Infrastructure가 구현한다.
            // 기기 저장소(LocalDataSource)는 저장 엔진이 플랫폼마다 달라 플랫폼이 구현한다.
            targets.append(.target(name: data, dependencies: [commonDomain, .target(name: domain)], path: "Core/Data/\(name)/Sources"))
            targets.append(.testTarget(
                name: "\(data)Tests",
                dependencies: [commonDomain, .target(name: domain), .target(name: data), .target(name: testing)],
                path: "Core/Data/\(name)/Tests"
            ))
            targets.append(.target(
                name: infrastructure,
                dependencies: [
                    commonDomain, networkInfrastructure, backendInfrastructure, .target(name: domain), .target(name: data),
                ],
                path: "Core/Infrastructure/\(name)/Sources"
            ))
            targets.append(.testTarget(
                name: "\(infrastructure)Tests",
                dependencies: [
                    commonDomain, networkInfrastructure, backendInfrastructure, networkTesting, timeTesting,
                    .target(name: data), .target(name: infrastructure),
                ],
                path: "Core/Infrastructure/\(name)/Tests"
            ))
        }
        return targets
    }
}

/// 화면 µFeature 하나의 Interface·구현·Testing·Tests. 폴더는 `Features/<화면>/`, 타깃 이름은 `SharedFeature<화면>`이다.
struct Screen {
    let name: String
    let area: Area
    /// 다른 영역의 Domain과 자식 화면 Interface.
    var dependencies: [Target.Dependency] = []
    /// 테스트가 더 쓰는 대역(다른 영역·자식 화면의 Testing).
    var testDependencies: [Target.Dependency] = []

    private var feature: String { "SharedFeature\(name)" }
    private var interface: String { "\(feature)Interface" }
    private var base: String { "Features/\(name)" }

    var libraryNames: [String] { [interface, feature, "\(feature)Testing"] }

    var targets: [Target] {
        let shared: [Target.Dependency] = [ribs, commonDomain, .target(name: area.domain)] + dependencies
        return [
            .target(name: interface, dependencies: shared, path: "\(base)/Interface/Sources"),
            .target(name: feature, dependencies: shared + [.target(name: interface)], path: "\(base)/Sources"),
            .target(name: "\(feature)Testing", dependencies: shared + [.target(name: interface)], path: "\(base)/Testing/Sources"),
            .testTarget(
                name: "\(feature)Tests",
                dependencies: shared + [
                    .target(name: feature), .target(name: interface), .target(name: "\(feature)Testing"),
                    .target(name: area.testing), presentationTesting, timeTesting,
                ] + testDependencies,
                path: "\(base)/Tests"
            ),
        ]
    }
}

let archive = Area(name: "Archive", hasDomainTests: true)
let genreMap = Area(
    name: "GenreMap",
    domainDependencies: ["SharedArchiveDomain"],
    hasDomainTests: true,
    domainTestDependencies: ["SharedArchiveTesting"]
)
let search = Area(name: "Search", domainDependencies: ["SharedArchiveDomain"], hasDomainTests: true)
let areas = [archive, genreMap, search]

let screens = [
    Screen(name: "Archive", area: archive),
    Screen(name: "ArchiveFolder", area: archive),
    Screen(name: "ArchiveFolderDetail", area: archive),
    Screen(
        name: "ArchiveEditor",
        area: archive,
        dependencies: ["SharedSearchDomain", "SharedGenreMapDomain"],
        testDependencies: ["SharedSearchTesting", "SharedGenreMapTesting"]
    ),
    Screen(
        name: "Search",
        area: search,
        dependencies: ["SharedArchiveDomain"],
        testDependencies: ["SharedArchiveTesting"]
    ),
    // 주변 음악을 인식해 기록할 곡을 고른다(SRC-013). 검색 화면에서 연다.
    Screen(
        name: "MusicRecognition",
        area: search,
        dependencies: ["SharedArchiveDomain"],
        testDependencies: ["SharedArchiveTesting"]
    ),
    // 저장한 기록, 크레이트의 곡, 장르 지도의 세부장르에서 단서를 따라가 새 곡을 찾는다(DIG-003, MAP-002).
    Screen(
        name: "Digging",
        area: search,
        dependencies: ["SharedArchiveDomain", presentation],
        testDependencies: ["SharedArchiveTesting"]
    ),
    // 디깅하다 담아 둔 곡(DIG-004). 디깅 화면과 아카이브 홈에서 연다.
    Screen(
        name: "Crate",
        area: archive,
        dependencies: ["SharedSearchDomain", presentation],
        testDependencies: ["SharedSearchTesting"]
    ),
    Screen(
        name: "GenreMap",
        area: genreMap,
        dependencies: ["SharedArchiveDomain"],
        testDependencies: ["SharedArchiveTesting"]
    ),
    // 음악 앱 선택(SET-002)과 음악 앱 계정 연결(SET-001).
    Screen(name: "Settings", area: archive),
    // 내 체크리스트(ARC-022). 설정 탭에서 시트로 연다.
    Screen(name: "MyChecklist", area: archive),
    // 많이 들은 아티스트 통계(ARC-024). 하단 통계 탭.
    Screen(name: "Stats", area: archive),
]

let coreTargets: [Target] = [
    .target(name: "SharedCommonDomain", path: "Core/Domain/Common/Sources"),
    .testTarget(name: "SharedCommonDomainTests", dependencies: [commonDomain], path: "Core/Domain/Common/Tests"),
    .target(name: "SharedNetworkInfrastructure", path: "Core/Infrastructure/Network/Sources"),
    .testTarget(
        name: "SharedNetworkInfrastructureTests",
        dependencies: [networkInfrastructure],
        path: "Core/Infrastructure/Network/Tests"
    ),
    .target(
        name: "SharedBackendInfrastructure",
        dependencies: [commonDomain, networkInfrastructure],
        path: "Core/Infrastructure/Backend/Sources"
    ),
    .testTarget(
        name: "SharedBackendInfrastructureTests",
        dependencies: [commonDomain, networkInfrastructure, backendInfrastructure, networkTesting],
        path: "Core/Infrastructure/Backend/Tests"
    ),
    .target(name: "SharedTimeInfrastructure", dependencies: [commonDomain], path: "Core/Infrastructure/Time/Sources"),
    .target(name: "SharedNetworkTesting", dependencies: [networkInfrastructure], path: "Core/Testing/Network/Sources"),
    .target(name: "SharedTimeTesting", dependencies: [commonDomain], path: "Core/Testing/Time/Sources"),
]

let presentationTargets: [Target] = [
    // 곡 목록 화면이 같이 쓰는 30초 미리듣기(COM-009).
    .target(name: "SharedPresentation", dependencies: [commonDomain], path: "Features/Common/Sources"),
    // 화면 테스트가 같이 쓰는 RIB 도우미(부모 Router).
    .target(name: "SharedPresentationTesting", dependencies: [ribs], path: "Features/Common/Testing/Sources"),
]

/// 조립 모듈은 모든 화면의 Interface·구현과 영역별 Data·Infrastructure를 안다.
let appDependencies: [Target.Dependency] = [ribs, commonDomain, networkInfrastructure, backendInfrastructure, "SharedTimeInfrastructure"]
    + areas.flatMap { area in (area.hasData ? [area.domain, area.data, area.infrastructure] : [area.domain]).map { .byName(name: $0) } }
    + screens.flatMap { ["SharedFeature\($0.name)Interface", "SharedFeature\($0.name)"].map { .byName(name: $0) } }

let appTargets: [Target] = [
    .target(name: "SharedAppRoot", dependencies: appDependencies, path: "App/Sources"),
    .testTarget(
        name: "SharedAppRootTests",
        dependencies: appDependencies + ["SharedAppRoot", networkTesting, timeTesting]
            + areas.map { .byName(name: $0.testing) }
            + screens.map { .byName(name: "SharedFeature\($0.name)Testing") },
        path: "App/Tests"
    ),
]

/// Tuist가 모듈별로 받을 수 있도록 테스트가 아닌 타깃마다 제품을 둔다.
let libraryNames = [
    "SharedCommonDomain", "SharedNetworkInfrastructure", "SharedBackendInfrastructure", "SharedTimeInfrastructure",
    "SharedNetworkTesting", "SharedTimeTesting", "SharedPresentation", "SharedPresentationTesting", "SharedAppRoot",
] + areas.flatMap(\.libraryNames) + screens.flatMap(\.libraryNames)

let package = Package(
    name: "Shared",
    // carti-RIBs-Swift의 최소 버전을 따른다. Linux에는 영향이 없다.
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: libraryNames.map { .library(name: $0, targets: [$0]) },
    dependencies: [
        .package(url: "https://github.com/carti1108/carti-RIBs-Swift.git", from: "0.4.0"),
    ],
    targets: coreTargets + areas.flatMap(\.targets) + screens.flatMap(\.targets) + presentationTargets + appTargets,
    swiftLanguageModes: [.v6]
)
