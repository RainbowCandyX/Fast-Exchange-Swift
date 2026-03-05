// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "FastExchange",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "FastExchangeCore", targets: ["FastExchangeCore"]),
        .executable(name: "FastExchange", targets: ["FastExchangeApp"]),
        .executable(name: "FastExchangeCLI", targets: ["FastExchangeCLI"]),
    ],
    targets: [
        .target(
            name: "FastExchangeCore",
            path: "Sources/FastExchangeCore"
        ),
        .executableTarget(
            name: "FastExchangeApp",
            dependencies: ["FastExchangeCore"],
            path: "Sources/FastExchangeApp"
        ),
        .executableTarget(
            name: "FastExchangeCLI",
            dependencies: ["FastExchangeCore"],
            path: "Sources/FastExchangeCLI"
        ),
    ]
)
