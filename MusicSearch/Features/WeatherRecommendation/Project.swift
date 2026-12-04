import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "WeatherRecommendation",
    settings: ProjectEnvironment.projectSettings,
    targets: [
        [Target.domainTargets(
            name: "WeatherRecommendation",
            dependencies: [
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core"))
            ],
            basePath: "Shared"
        )],
        [Target.dataTargets(
            name: "WeatherRecommendation",
            dependencies: [
                .target(name: "WeatherRecommendationDomain"),
                .project(target: "MSInfrastructure", path: .relativeToRoot("MusicSearch/Core"))
            ],
            basePath: "Shared"
        )],
        Target.microFeatureTargets(
            name: "WeatherRecommendation",
            interfaceDependencies: [
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "WeatherRecommendationDomain"),
                .external(name: "CartiRIBsConcurrency")
            ],
            implementationDependencies: [
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "WeatherRecommendationDomain"),
                .project(target: "MSDesignSystem", path: .relativeToRoot("MusicSearch/Core"))
            ],
            testingDependencies: [
                .project(target: "MSTesting", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "WeatherRecommendationDomain"),
                .project(target: "MSUtil", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "FeatureWeatherRecommendation"),
                .project(target: "MSDesignSystem", path: .relativeToRoot("MusicSearch/Core"))
            ],
            testsDependencies: [
                .project(target: "MSDesignSystem", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSTesting", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "WeatherRecommendationDomain"),
                .target(name: "WeatherRecommendationData"),
                .external(name: "NetworkLayer")],
            exampleDependencies: [
                .project(target: "MSTesting", path: .relativeToRoot("MusicSearch/Core")),
                .project(target: "MSDomain", path: .relativeToRoot("MusicSearch/Core")),
                .target(name: "WeatherRecommendationDomain"),
                .project(target: "MSUtil", path: .relativeToRoot("MusicSearch/Core"))
            ],
            folderName: "Feature"
        )
    ].flatMap { $0 },
    schemes: [
        .scheme(
            name: "FeatureWeatherRecommendationExample",
            buildAction: .buildAction(targets: ["FeatureWeatherRecommendationExample"])
        )
    ]
)
