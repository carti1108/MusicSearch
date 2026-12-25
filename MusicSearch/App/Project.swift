import ProjectDescription
import ProjectDescriptionHelpers

/// 앱의 조립 코드(`Sources/Composition`)가 직접 import하는 모듈.
let compositionDependencies: [TargetDependency] = [
    .project(target: "IOSPlatform", path: .relativeToRoot("MusicSearch/Platform")),
    .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
    .external(name: "SharedAppRoot"),
    .external(name: "SharedCommonDomain"),
]

let project = Project(
    name: "MusicSearchApp",
    settings: ProjectEnvironment.projectSettings,
    targets: [
        .target(
            name: "MusicSearch",
            destinations: [.iPhone],
            product: .app,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MusicSearch",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .extendingDefault(with: [
                "BFF_BASE_URL": "$(BFF_BASE_URL)",
                "NSAppTransportSecurity": ["NSAllowsLocalNetworking": true],
                "NSLocalNetworkUsageDescription": "개발 중인 추천 서버(MusicSearch-Back)에 연결하기 위해 로컬 네트워크 접근이 필요합니다.",
                "SPOTIFY_CLIENT_ID": "$(SPOTIFY_CLIENT_ID)",
                "UILaunchStoryboardName": "LaunchScreen",
                "UIBackgroundModes": ["audio"],
                "LSApplicationQueriesSchemes": ["spotify"],
                "CFBundleURLTypes": [
                    [
                        "CFBundleURLName": "com.carti.MusicSearch",
                        "CFBundleURLSchemes": ["musicsearch"]
                    ]
                ],
                "UIApplicationSceneManifest": [
                    "UIApplicationSupportsMultipleScenes": false,
                    "UISceneConfigurations": [
                        "UIWindowSceneSessionRoleApplication": [
                            [
                                "UISceneConfigurationName": "Default Configuration",
                                "UISceneDelegateClassName": "$(PRODUCT_MODULE_NAME).SceneDelegate"
                            ]
                        ]
                    ]
                ]
            ]),
            sources: ["Sources/**"],
            resources: ["Resources/**"],
            dependencies: [
                .project(target: "MSDesignSystem", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSInfrastructure", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSUtil", path: .relativeToRoot("MusicSearch/Core")),
                // Shared AppRoot를 iOS 화면·포트로 시작한다(#43)
                .project(target: "IOSScreens", path: .relativeToRoot("MusicSearch/Screens")),
                // DEBUG 목 기록 시드(`-seedMockArchive`)에만 쓴다
                .external(name: "SharedArchiveData"),
                .external(name: "SharedArchiveDomain"),
                .external(name: "SharedArchiveTesting"),
                .external(name: "RIBsUIKit"),
                .external(name: "NetworkLayer"),
                .external(name: "Kingfisher")
            ] + compositionDependencies,
            settings: ProjectEnvironment.appSettings
        ),
        // 앱을 띄우지 않고 조립만 검사한다. 앱을 호스트로 쓰면 테스트가 실제 저장소를 열어, 조립 소스를 직접 컴파일한다.
        .target(
            name: "MusicSearchTests",
            destinations: [.iPhone],
            product: .unitTests,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MusicSearchTests",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Tests/**", "Sources/Composition/**"],
            dependencies: compositionDependencies,
            settings: ProjectEnvironment.projectSettings
        )
    ]
)
