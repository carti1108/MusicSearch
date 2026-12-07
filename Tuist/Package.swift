// swift-tools-version: 5.9
import PackageDescription

#if TUIST
    import ProjectDescription

    // Xcode 27에서 지원하지 않는 외부 패키지의 낮은 deployment target(iOS 12~13, macOS 10.15)을 최소 지원 버전으로 올린다.
    // Tuist는 패키지 타깃 레벨에 deployment target을 쓰기 때문에 baseSettings로는 덮어쓸 수 없어 타깃별로 지정한다.
    let minimumDeploymentTargetSettings: Settings = .settings(base: [
        "IPHONEOS_DEPLOYMENT_TARGET": "15.0",
        "MACOSX_DEPLOYMENT_TARGET": "12.0"
    ])

    let lowDeploymentTargetPackageTargets: [String] = [
        // Kingfisher
        "Kingfisher",
        // swift-async-algorithms
        "AsyncAlgorithms",
        // swift-collections
        "ContainersPreview", "DequeModule", "InternalCollectionsUtilities", "OrderedCollections",
        // swift-concurrency-extras
        "ConcurrencyExtras",
        // swift-identified-collections
        "IdentifiedCollections",
        // swift-issue-reporting
        "IssueReporting",
        // swift-syntax
        "SwiftBasicFormat", "SwiftCompilerPlugin", "SwiftCompilerPluginMessageHandling", "SwiftDiagnostics",
        "SwiftIfConfig", "SwiftOperators", "SwiftParser", "SwiftParserDiagnostics", "SwiftSyntax",
        "SwiftSyntax509", "SwiftSyntax510", "SwiftSyntax600", "SwiftSyntax601", "SwiftSyntax602", "SwiftSyntax603",
        "SwiftSyntaxBuilder", "SwiftSyntaxMacroExpansion", "SwiftSyntaxMacros", "_SwiftSyntaxCShims"
    ]

    let packageSettings = PackageSettings(
        productTypes: [
            "ComposableArchitecture": .framework,
            "Kingfisher": .framework,
            "CartiRIBsConcurrency": .framework,
            "NetworkLayer": .framework
        ],
        targetSettings: Dictionary(
            uniqueKeysWithValues: lowDeploymentTargetPackageTargets.map { ($0, minimumDeploymentTargetSettings) }
        )
    )
#endif

let package = Package(
    name: "MusicSearchDependencies",
    dependencies: [
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "8.0.0"),
        .package(url: "https://github.com/carti1108/carti-RIBs-Concurrency", branch: "main"),
        .package(url: "https://github.com/carti1108/NetworkLayer.git", branch: "main"),
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture.git", from: "1.10.0"),
        // 플랫폼 공용 패키지(ADR-0016). iOS 셸이 AppRoot와 포트를 쓴다(#43).
        .package(path: "../Shared"),
        // iOS 셸이 RIBsUIKit(WindowViewHost)을 직접 쓴다. 버전은 Shared와 맞춘다.
        .package(url: "https://github.com/carti1108/carti-RIBs-Swift.git", from: "0.4.0")
    ]
)
