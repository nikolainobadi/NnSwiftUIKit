// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "NnSwiftUIKit",
    platforms: [
        .iOS(.v17),
        .macOS(.v27),
        .watchOS(.v10)
    ],
    products: [
        .library(
            name: "NnSwiftUIKit",
            targets: ["NnSwiftUIKit"]),
    ],
    targets: [
        .target(
            name: "NnSwiftUIKit",
        ),
        .testTarget(
            name: "NnSwiftUIKitTests",
            dependencies: ["NnSwiftUIKit"]
        ),
    ]
)
