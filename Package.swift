// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SwiftTime",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "SwiftTime", targets: ["SwiftTime"])
    ],
    targets: [
        .executableTarget(
            name: "SwiftTime",
            path: "Sources",
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ]
        ),
    ]
)
