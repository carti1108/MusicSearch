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
                "LASTFM_API_KEY": "$(LASTFM_API_KEY)",
                "SPOTIFY_CLIENT_ID": "$(SPOTIFY_CLIENT_ID)",
                "SPOTIFY_CLIENT_SECRET": "$(SPOTIFY_CLIENT_SECRET)",
                "UILaunchStoryboardName": "LaunchScreen",
                "UIUserInterfaceStyle": "Dark",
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
                .project(target: "FeatureMusicDigging", path: .relativeToRoot("MusicSearch/Features/MusicDigging")),
                .project(target: "FeatureMusicDiggingInterface", path: .relativeToRoot("MusicSearch/Features/MusicDigging")),
                .project(target: "FeatureTrackSearch", path: .relativeToRoot("MusicSearch/Features/TrackSearch")),
                .project(target: "FeatureTrackSearchInterface", path: .relativeToRoot("MusicSearch/Features/TrackSearch")),
                
                .project(target: "FeatureArchive", path: .relativeToRoot("MusicSearch/Features/Archive")),
                .project(target: "FeatureArchiveInterface", path: .relativeToRoot("MusicSearch/Features/Archive")),
                
                .project(target: "FeatureSettings", path: .relativeToRoot("MusicSearch/Features/Settings")),
                .project(target: "FeatureSettingsInterface", path: .relativeToRoot("MusicSearch/Features/Settings")),
                
                .project(target: "MSDesignSystem", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSInfrastructure", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "TrackSearchData", path: .relativeToRoot("MusicSearch/Features/TrackSearch")),
                .project(target: "MusicDiggingData", path: .relativeToRoot("MusicSearch/Features/MusicDigging")),
                .project(target: "ArchiveDomain", path: .relativeToRoot("MusicSearch/Features/Archive")),
                .project(target: "ArchiveData", path: .relativeToRoot("MusicSearch/Features/Archive")),
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSUtil", path: .relativeToRoot("MusicSearch/Core")),
                
                // 새 진입점(#43): Shared AppRoot를 iOS 화면·포트로 시작한다
                .project(target: "IOSScreens", path: .relativeToRoot("MusicSearch/Screens")),
                .project(target: "IOSPlatform", path: .relativeToRoot("MusicSearch/Platform")),
                .external(name: "SharedAppRoot"),
                // DEBUG 목 기록 시드(`-seedMockArchive`)에만 쓴다
                .external(name: "SharedArchiveTesting"),
                .external(name: "RIBsUIKit"),

                .external(name: "NetworkLayer"),
                .external(name: "CartiRIBsConcurrency"),
                .external(name: "Kingfisher")
            ],
            settings: ProjectEnvironment.appSettings
        )
    ]
)
