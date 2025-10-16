// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SuiGRPCSwift",
    platforms: [
        .iOS(.v14),
        .macOS(.v11),
        .tvOS(.v14),
        .watchOS(.v7)
    ],
    products: [
        .library(
            name: "SuiGRPC",
            targets: ["SuiGRPC"]
        ),
        .executable(
            name: "SuiGRPCExample",
            targets: ["SuiGRPCExample"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/grpc/grpc-swift.git",
            from: "1.19.0"
        ),
        .package(
            url: "https://github.com/apple/swift-protobuf.git",
            from: "1.24.0"
        )
    ],
    targets: [
        .target(
            name: "SuiGRPC",
            dependencies: [
                .product(name: "GRPC", package: "grpc-swift"),
                .product(name: "SwiftProtobuf", package: "swift-protobuf")
            ],
            path: "Sources/SuiGRPC"
        ),
        .executableTarget(
            name: "SuiGRPCExample",
            dependencies: ["SuiGRPC"],
            path: "Sources/SuiGRPCExample"
        ),
        .testTarget(
            name: "SuiGRPCTests",
            dependencies: ["SuiGRPC"],
            path: "Tests/SuiGRPCTests"
        )
    ]
)