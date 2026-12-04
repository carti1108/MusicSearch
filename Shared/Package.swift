// swift-tools-version: 6.0
import PackageDescription

// 플랫폼 공용 패키지(ADR-0016). carti-RIBs-Swift TodoModular 샘플의 µFeature 구조를 따른다.
// SharedCore와 SharedData는 Foundation에 의존하지 않는다. 피처 Impl을 잇는 곳은 SharedAppRoot 하나다.

let ribs: Target.Dependency = .product(name: "RIBs", package: "carti-RIBs-Swift")

/// Tuist가 모듈별로 받을 수 있도록 테스트가 아닌 타깃마다 제품을 둔다.
let libraryNames = ["SharedCore", "SharedCoreTesting", "SharedData", "SharedAppRoot"]

let package = Package(
    name: "Shared",
    // carti-RIBs-Swift의 최소 버전을 따른다. Linux에는 영향이 없다.
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: libraryNames.map { .library(name: $0, targets: [$0]) },
    dependencies: [
        .package(url: "https://github.com/carti1108/carti-RIBs-Swift.git", from: "0.3.1"),
    ],
    targets: [
        .target(name: "SharedCore", dependencies: [ribs], path: "Core/Sources"),
        // 피처 테스트도 쓰는 가짜 구현(메모리 저장소, 고정 시차 달력).
        .target(name: "SharedCoreTesting", dependencies: ["SharedCore"], path: "Core/Testing"),
        .testTarget(name: "SharedCoreTests", dependencies: ["SharedCore", "SharedCoreTesting"], path: "Core/Tests"),
        .target(name: "SharedData", dependencies: ["SharedCore"], path: "Data/Sources"),
        .testTarget(name: "SharedDataTests", dependencies: ["SharedData"], path: "Data/Tests"),
        .target(name: "SharedAppRoot", dependencies: [ribs, "SharedCore", "SharedData"], path: "App/Sources"),
        .testTarget(name: "SharedAppRootTests", dependencies: [ribs, "SharedAppRoot"], path: "App/Tests"),
    ],
    swiftLanguageModes: [.v6]
)
