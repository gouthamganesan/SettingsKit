// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SettingsKit",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "SettingsKit",
            targets: ["SettingsKit"]
        ),
        .executable(
            name: "SettingsKitDemo",
            targets: ["SettingsKitDemo"]
        ),
    ],
    targets: [
        .target(
            name: "SettingsKit",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .executableTarget(
            name: "SettingsKitDemo",
            dependencies: ["SettingsKit"],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
    ]
)
