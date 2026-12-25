import ProjectDescription
import ProjectDescriptionHelpers

// Shared 화면 계약의 iOS 구현(#43). UIKit 셸(탭·내비게이션·모달) 위에 SwiftUI 화면을 올린다.
// Shared와 같이 Swift 6 언어 모드로 빌드한다.
let screensSettings: Settings = .settings(
    base: ProjectEnvironment.projectSettings.base.merging(["SWIFT_VERSION": "6.0"]) { _, new in new },
    configurations: ProjectEnvironment.projectSettings.configurations
)

let sharedScreens = [
    "Archive", "ArchiveFolder", "ArchiveFolderDetail", "ArchiveEditor", "Search", "GenreMap", "Settings", "MyChecklist", "Stats",
    "MusicRecognition", "Digging", "Crate",
]

/// `IOSScreens`와 그 테스트가 직접 import하는 모듈.
let screensDependencies: [TargetDependency] = [
    .external(name: "RIBs"),
    .external(name: "RIBsUIKit"),
    .external(name: "SharedAppRoot"),
    .external(name: "SharedCommonDomain"),
    .external(name: "SharedArchiveDomain"),
    .external(name: "SharedSearchDomain"),
    .external(name: "SharedGenreMapDomain"),
    .external(name: "SharedPresentation"),
    .project(target: "MSDesignSystem", path: "../Core"),
] + sharedScreens.map { .external(name: "SharedFeature\($0)Interface") }

/// 화면 하나만 띄우는 Example 앱(µFeature Example). Shared는 멀티플랫폼 패키지라 Example을 iOS 쪽에 둔다(ADR-0019).
/// 실제 Data·Infrastructure 대신 Shared Testing 대역을 꽂는다.
func exampleTarget(screen: String, resources: ResourceFileElements? = nil, dependencies: [TargetDependency]) -> Target {
    .target(
        name: "SharedFeature\(screen)Example",
        destinations: [.iPhone],
        product: .app,
        bundleId: "\(ProjectEnvironment.bundlePrefix).SharedFeature\(screen)Example",
        deploymentTargets: ProjectEnvironment.deploymentTarget,
        infoPlist: .extendingDefault(with: [
            "UILaunchScreen": [:],
            "UIBackgroundModes": ["audio"],
            "UIApplicationSceneManifest": [
                "UIApplicationSupportsMultipleScenes": false,
                "UISceneConfigurations": [
                    "UIWindowSceneSessionRoleApplication": [
                        [
                            "UISceneConfigurationName": "Default Configuration",
                            "UISceneDelegateClassName": "$(PRODUCT_MODULE_NAME).SceneDelegate",
                        ],
                    ],
                ],
            ],
        ]),
        sources: ["Examples/\(screen)/Sources/**", "Examples/Common/**"],
        resources: resources,
        dependencies: [
            .target(name: "IOSScreens"),
            .external(name: "RIBs"),
            .external(name: "RIBsUIKit"),
            .external(name: "SharedPresentationTesting"),
            .external(name: "SharedFeature\(screen)"),
            .external(name: "SharedFeature\(screen)Interface"),
            .external(name: "SharedFeature\(screen)Testing"),
        ] + dependencies,
        settings: screensSettings
    )
}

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
            dependencies: screensDependencies,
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
                .external(name: "SharedTimeTesting"),
            ] + screensDependencies,
            settings: screensSettings
        ),
        exampleTarget(screen: "ArchiveEditor", dependencies: [
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
            .external(name: "SharedCommonDomain"),
            .external(name: "SharedGenreMapDomain"),
            .external(name: "SharedGenreMapTesting"),
            .external(name: "SharedSearchDomain"),
            .external(name: "SharedSearchTesting"),
        ]),
        exampleTarget(screen: "Archive", dependencies: [
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        exampleTarget(screen: "ArchiveFolder", dependencies: [
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        exampleTarget(screen: "ArchiveFolderDetail", dependencies: [
            .external(name: "SharedCommonDomain"),
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        // 전체 세부장르를 그려 보려고 앱 내장 지도 파일만 같이 쓴다.
        exampleTarget(screen: "GenreMap", resources: ["../Platform/Resources/genre-map.json"], dependencies: [
            .external(name: "SharedCommonDomain"),
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
            .external(name: "SharedGenreMapDomain"),
            .external(name: "SharedGenreMapTesting"),
        ]),
        exampleTarget(screen: "Settings", dependencies: [
            .external(name: "SharedCommonDomain"),
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        exampleTarget(screen: "Stats", dependencies: [
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        exampleTarget(screen: "MyChecklist", dependencies: [
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        exampleTarget(screen: "MusicRecognition", dependencies: [
            .external(name: "SharedSearchDomain"),
            .external(name: "SharedSearchTesting"),
            .external(name: "SharedTimeInfrastructure"),
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        exampleTarget(screen: "Digging", dependencies: [
            .external(name: "SharedSearchDomain"),
            .external(name: "SharedSearchTesting"),
            .external(name: "SharedCommonDomain"),
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        exampleTarget(screen: "Crate", dependencies: [
            .external(name: "SharedSearchDomain"),
            .external(name: "SharedSearchTesting"),
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
        exampleTarget(screen: "Search", dependencies: [
            .external(name: "SharedCommonDomain"),
            .external(name: "SharedSearchDomain"),
            .external(name: "SharedSearchTesting"),
            .external(name: "SharedTimeInfrastructure"),
            .external(name: "SharedArchiveDomain"),
            .external(name: "SharedArchiveTesting"),
        ]),
    ]
)
