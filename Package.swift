// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "StandUpBuddy",
    platforms: [.macOS(.v15)],
    targets: [
        .executableTarget(name: "StandUpBuddy")
    ],
    swiftLanguageModes: [.v5]
)
