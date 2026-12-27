// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "HabitPilotModels",
    targets: [
        .target(name: "HabitPilotModels", path: "HabitPilot/Models"),
        .testTarget(name: "HabitPilotModelsTests", dependencies: ["HabitPilotModels"])
    ]
)
