import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "Core",
    settings: ProjectEnvironment.projectSettings,
    targets: [
        .target(
            name: "MSDesignSystem",
            destinations: [.iPhone],
            product: .staticFramework,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSDesignSystem",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["DesignSystem/Sources/**"],
            resources: ["DesignSystem/Resources/**"],
            settings: ProjectEnvironment.projectSettings
        ),
        .target(
            name: "MSDesignSystemTests",
            destinations: [.iPhone],
            product: .unitTests,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSDesignSystemTests",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["DesignSystem/Tests/**"],
            dependencies: [
                .target(name: "MSDesignSystem")
            ],
            settings: ProjectEnvironment.projectSettings
        ),
        .target(
            name: "MSDesignSystemExample",
            destinations: [.iPhone],
            product: .app,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSDesignSystemExample",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .extendingDefault(with: ["UILaunchScreen": [:]]),
            sources: ["DesignSystem/Example/Sources/**"],
            dependencies: [
                .target(name: "MSDesignSystem")
            ],
            settings: ProjectEnvironment.projectSettings
        ),
        .target(
            name: "MSUtil",
            destinations: [.iPhone],
			product: .staticFramework,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSUtil",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Util/**"],
            dependencies: [
                .target(name: "MSDesignSystem"),
                .external(name: "Kingfisher")
            ],
            settings: ProjectEnvironment.projectSettings
        ),
        .target(
            name: "MSDomain",
            destinations: [.iPhone],
            product: .staticFramework,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSDomain",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: [
                "Domain/Entities/**",
                "Domain/Interfaces/**",
                "Domain/UseCases/**",
                "Domain/Util/**"
            ],
            dependencies: [
                .target(name: "MSUtil")
            ],
            settings: ProjectEnvironment.projectSettings
        ),
        .target(
            name: "MSDomainTests",
            destinations: [.iPhone],
            product: .unitTests,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSDomainTests",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Domain/Tests/**"],
            dependencies: [
                .target(name: "MSDomain"),
                .target(name: "MSTesting"),
                .target(name: "MSUtil")
            ],
            settings: ProjectEnvironment.projectSettings
        ),
        .target(
            name: "MSInfrastructure",
            destinations: [.iPhone],
            product: .staticFramework,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSInfrastructure",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: [
                .glob("Infrastructure/**", excluding: ["Infrastructure/**/Tests/**"])
            ],
            dependencies: [
                .target(name: "MSDomain"),
                .external(name: "NetworkLayer")
            ],
            settings: ProjectEnvironment.projectSettings
        ),
        .target(
            name: "MSInfrastructureTests",
            destinations: [.iPhone],
            product: .unitTests,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSInfrastructureTests",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Infrastructure/**/Tests/**"],
            dependencies: [
                .target(name: "MSInfrastructure"),
                .target(name: "MSDomain"),
                .target(name: "MSTesting"),
                .target(name: "MSUtil")
            ],
            settings: ProjectEnvironment.projectSettings
        ),
        .target(
            name: "MSTesting",
            destinations: [.iPhone],
            product: .staticFramework,
            bundleId: "\(ProjectEnvironment.bundlePrefix).MSTesting",
            deploymentTargets: ProjectEnvironment.deploymentTarget,
            infoPlist: .default,
            sources: ["Testing/Sources/**"],
            dependencies: [
                .target(name: "MSDomain"),
                .external(name: "NetworkLayer")
            ],
            settings: ProjectEnvironment.projectSettings
        )
    ],
    schemes: [
        .scheme(
            name: "MSDesignSystemExample",
            buildAction: .buildAction(targets: ["MSDesignSystemExample"])
        )
    ]
)
