// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HubKit",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "HubKit", targets: ["HubKit"]),
    ],
    targets: [
        .target(name: "HubKit"),
        .testTarget(name: "HubKitTests", dependencies: ["HubKit"]),
    ]
)
