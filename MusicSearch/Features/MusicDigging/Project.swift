import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "MusicDigging",
    settings: ProjectEnvironment.projectSettings,
    targets: [
        [Target.domainTargets(
            name: "MusicDigging",
            dependencies: [
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "TrackSearchDomain", path: .relativeToRoot("MusicSearch/Features/TrackSearch"))
            ],
            basePath: "Shared"
        )],
        [Target.dataTargets(
            name: "MusicDigging",
            dependencies: [
                .target(name: "MusicDiggingDomain"),
                .project(target: "MSInfrastructure", path: .relativeToRoot("MusicSearch/Core"))
            ],
            basePath: "Shared"
        )],
        Target.microFeatureTargets(
            name: "MusicDigging",
            interfaceDependencies: [
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "MusicDiggingDomain"),
                .external(name: "CartiRIBsConcurrency")
            ],
            implementationDependencies: [
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "MusicDiggingDomain"),
                .project(target: "MSDesignSystem", path: .relativeToRoot("MusicSearch/Core"))
            ],
            testingDependencies: [
                .project(target: "MSTesting", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "MusicDiggingDomain"),
                .project(target: "MSUtil", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "FeatureMusicDigging")
            ],
            testsDependencies: [
                .project(target: "MSDesignSystem", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSTesting", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "MusicDiggingDomain"),
                .target(name: "MusicDiggingData"),
                .external(name: "NetworkLayer")
            ],
            exampleDependencies: [
                .project(target: "MSTesting", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "MusicDiggingDomain"),
                .project(target: "MSUtil", path: .relativeToRoot("MusicSearch/Core"))
            ],
            folderName: "Feature"
        )
    ].flatMap { $0 },
    schemes: [
        .scheme(
            name: "FeatureMusicDiggingExample",
            buildAction: .buildAction(targets: ["FeatureMusicDiggingExample"])
        )
    ]
)
