import ProjectDescription
import ProjectDescriptionHelpers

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
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSUtil", path: .relativeToRoot("MusicSearch/Core")),
                // Shared AppRoot를 iOS 화면·포트로 시작한다(#43)
                .project(target: "IOSScreens", path: .relativeToRoot("MusicSearch/Screens")),
                .project(target: "IOSPlatform", path: .relativeToRoot("MusicSearch/Platform")),
                .external(name: "SharedAppRoot"),
                // DEBUG 목 기록 시드(`-seedMockArchive`)에만 쓴다
                .external(name: "SharedArchiveDomain"),
                .external(name: "SharedArchiveTesting"),
                .external(name: "RIBsUIKit"),
                .external(name: "NetworkLayer"),
                .external(name: "Kingfisher")
            ],
            settings: ProjectEnvironment.appSettings
        )
    ]
)
