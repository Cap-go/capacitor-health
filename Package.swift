// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CapgoCapacitorHealth",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "CapgoCapacitorHealth",
            targets: ["HealthPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor.git", from: "9.0.0")
    ],
    targets: [
        .target(
            name: "HealthPlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor")
            ],
            path: "ios/Sources/HealthPlugin",
            linkerSettings: [
                .linkedFramework("HealthKit")
            ]),
        .testTarget(
            name: "HealthPluginTests",
            dependencies: ["HealthPlugin"],
            path: "ios/Tests/HealthPluginTests")
    ]
)
