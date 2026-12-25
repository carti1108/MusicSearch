import ProjectDescription
import ProjectDescriptionHelpers

// Shared 포트의 iOS 구현(#43). SwiftData 저장소, URLSession 전송, 파일 캐시, 내장 장르 맵, Spotify 내보내기 어댑터.
// Shared와 같이 Swift 6 언어 모드로 빌드한다.
let platformSettings: Settings = .settings(
    base: ProjectEnvironment.projectSettings.base.merging(["SWIFT_VERSION": "6.0"]) { _, new in new },
    configurations: ProjectEnvironment.projectSettings.configurations
)

/// `IOSPlatform`과 그 테스트가 직접 import하는 모듈.
let platformDependencies: [TargetDependency] = [
    .external(name: "SharedCommonDomain"),
    .external(name: "SharedArchiveData"),
    .external(name: "SharedArchiveDomain"),
    .external(name: "SharedGenreMapDomain"),
    .external(name: "SharedNetworkInfrastructure"),
    .project(target: "MSDomain", path: "../Core"),
]

let project = Project(
    name: "Platform",
    settings: platformSettings,
    targets: [
        .target(
            name: "IOSPlatform",
            destinations: [.iPhone],
            product: .staticFramework,
            bundleId: "\(ProjectEnvironment.bundlePrefix).IOSPlatform",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Sources/**"],
            resources: ["Resources/**"],
            dependencies: platformDependencies,
            settings: platformSettings
        ),
        .target(
            name: "IOSPlatformTests",
            destinations: [.iPhone],
            product: .unitTests,
            bundleId: "\(ProjectEnvironment.bundlePrefix).IOSPlatformTests",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Tests/**"],
            dependencies: [.target(name: "IOSPlatform")] + platformDependencies,
            settings: platformSettings
        ),
    ]
)
