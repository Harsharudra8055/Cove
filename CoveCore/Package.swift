// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CoveCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "CoveCore", targets: ["CoveDomain", "CoveData"])],
    targets: [
        .target(name: "CoveDomain"),
        .target(name: "CoveData", dependencies: ["CoveDomain"]),
        .testTarget(name: "CoveCoreTests", dependencies: ["CoveDomain", "CoveData"])
    ]
)
