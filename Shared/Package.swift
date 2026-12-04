// swift-tools-version: 6.0
import PackageDescription

// 플랫폼 공용 패키지(ADR-0016). 폴더와 타깃은 기존 iOS 앱(`MusicSearch/`)의 구조를 따른다.
//   Core/Domain, Core/Infrastructure, Core/Testing
//   Features/<피처>/Shared/{Domain, Data, Testing}
// Domain 타깃은 Foundation에 의존하지 않는다. Data 구현을 아는 곳은 조립 모듈 SharedAppRoot 하나다.

let ribs: Target.Dependency = .product(name: "RIBs", package: "carti-RIBs-Swift")

/// 피처의 계층 타깃. 계층 폴더가 없는 피처는 그 타깃을 만들지 않는다.
struct Feature {
    let name: String
    var domainDependencies: [Target.Dependency] = []
    var hasDomainTests = false
    var domainTestDependencies: [Target.Dependency] = []
    var hasData = true

    var path: String { "Features/\(name)/Shared" }
    var domain: String { "Shared\(name)Domain" }
    var data: String { "Shared\(name)Data" }
    var testing: String { "Shared\(name)Testing" }

    var libraryNames: [String] { [domain, testing] + (hasData ? [data] : []) }

    var targets: [Target] {
        var targets: [Target] = [
            .target(
                name: domain,
                dependencies: ["SharedDomain"] + domainDependencies,
                path: "\(path)/Domain/Sources"
            ),
            .target(
                name: testing,
                dependencies: ["SharedDomain", .target(name: domain)],
                path: "\(path)/Testing/Sources"
            ),
        ]
        if hasDomainTests {
            targets.append(.testTarget(
                name: "\(domain)Tests",
                dependencies: ["SharedDomain", .target(name: domain), .target(name: testing)] + domainTestDependencies,
                path: "\(path)/Domain/Tests"
            ))
        }
        if hasData {
            targets.append(.target(
                name: data,
                dependencies: ["SharedDomain", "SharedInfrastructure", .target(name: domain)],
                path: "\(path)/Data/Sources"
            ))
            targets.append(.testTarget(
                name: "\(data)Tests",
                dependencies: ["SharedDomain", "SharedInfrastructure", "SharedTesting", .target(name: domain), .target(name: data)],
                path: "\(path)/Data/Tests"
            ))
        }
        return targets
    }
}

let features = [
    Feature(name: "Archive", hasDomainTests: true),
    Feature(
        name: "GenreMap",
        domainDependencies: ["SharedArchiveDomain"],
        hasDomainTests: true,
        domainTestDependencies: ["SharedArchiveTesting"]
    ),
    Feature(name: "Crate"),
    Feature(name: "Search"),
]

let coreTargets: [Target] = [
    .target(name: "SharedDomain", path: "Core/Domain/Sources"),
    .testTarget(name: "SharedDomainTests", dependencies: ["SharedDomain"], path: "Core/Domain/Tests"),
    .target(name: "SharedInfrastructure", dependencies: ["SharedDomain"], path: "Core/Infrastructure/Sources"),
    .testTarget(name: "SharedInfrastructureTests", dependencies: ["SharedInfrastructure"], path: "Core/Infrastructure/Tests"),
    // 여러 피처 테스트가 쓰는 대역(전송 스텁).
    .target(name: "SharedTesting", dependencies: ["SharedInfrastructure"], path: "Core/Testing/Sources"),
]

let appTargets: [Target] = [
    .target(name: "SharedAppRoot", dependencies: [ribs], path: "App/Sources"),
    .testTarget(name: "SharedAppRootTests", dependencies: [ribs, "SharedAppRoot"], path: "App/Tests"),
]

/// Tuist가 모듈별로 받을 수 있도록 테스트가 아닌 타깃마다 제품을 둔다.
let libraryNames = ["SharedDomain", "SharedInfrastructure", "SharedTesting", "SharedAppRoot"] + features.flatMap(\.libraryNames)

let package = Package(
    name: "Shared",
    // carti-RIBs-Swift의 최소 버전을 따른다. Linux에는 영향이 없다.
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: libraryNames.map { .library(name: $0, targets: [$0]) },
    dependencies: [
        .package(url: "https://github.com/carti1108/carti-RIBs-Swift.git", from: "0.3.1"),
    ],
    targets: coreTargets + features.flatMap(\.targets) + appTargets,
    swiftLanguageModes: [.v6]
)
