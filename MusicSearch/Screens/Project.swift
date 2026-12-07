import ProjectDescription
import ProjectDescriptionHelpers

// Shared 화면 계약의 iOS 구현(#43). UIKit 셸(탭·내비게이션·모달) 위에 SwiftUI 화면을 올린다.
// Shared와 같이 Swift 6 언어 모드로 빌드한다.
let screensSettings: Settings = .settings(
    base: ProjectEnvironment.projectSettings.base.merging(["SWIFT_VERSION": "6.0"]) { _, new in new },
    configurations: ProjectEnvironment.projectSettings.configurations
)

let sharedScreens = ["Archive", "ArchiveFolder", "ArchiveFolderDetail", "ArchiveEditor", "Search", "GenreMap", "GenreCrate"]

let project = Project(
    name: "Screens",
    settings: screensSettings,
    targets: [
        .target(
            name: "IOSScreens",
            destinations: [.iPhone],
            product: .staticFramework,
            bundleId: "\(ProjectEnvironment.bundlePrefix).IOSScreens",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Sources/**"],
            dependencies: [
                .external(name: "RIBs"),
                .external(name: "RIBsUIKit"),
                .external(name: "SharedAppRoot"),
                .external(name: "SharedCommonDomain"),
                .external(name: "SharedArchiveDomain"),
                .external(name: "SharedSearchDomain"),
                .project(target: "MSDesignSystem", path: "../Core"),
            ] + sharedScreens.map { .external(name: "SharedFeature\($0)Interface") },
            settings: screensSettings
        ),
        .target(
            name: "IOSScreensTests",
            destinations: [.iPhone],
            product: .unitTests,
            bundleId: "\(ProjectEnvironment.bundlePrefix).IOSScreensTests",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Tests/**"],
            dependencies: [
                .target(name: "IOSScreens"),
                .external(name: "SharedArchiveTesting"),
                .external(name: "SharedNetworkTesting"),
                .external(name: "SharedGenreMapTesting"),
                .external(name: "SharedCrateTesting"),
                .external(name: "SharedTimeTesting"),
            ],
            settings: screensSettings
        ),
    ]
)
