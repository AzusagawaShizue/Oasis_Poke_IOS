// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TexasHoldem",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(name: "TexasHoldem", targets: ["TexasHoldem"]),
        .library(name: "TexasHoldemUI", targets: ["TexasHoldemUI"]),
        .library(name: "TexasHoldemTestKit", targets: ["TexasHoldemTestKit"]),
        .executable(name: "TestKitCLI", targets: ["TestKitCLI"]) 
    ],
    targets: [
        .target(name: "TexasHoldem", path: "Sources/TexasHoldem"),
        .target(name: "TexasHoldemUI", dependencies: ["TexasHoldem"], path: "Sources/TexasHoldemUI"),
        .target(name: "TexasHoldemTestKit", dependencies: ["TexasHoldem"], path: "Sources/TexasHoldemTestKit"),
        .testTarget(name: "TexasHoldemTests", dependencies: ["TexasHoldem"], path: "Tests/TexasHoldemTests"),
        .testTarget(name: "TestKitTests", dependencies: ["TexasHoldemTestKit", "TexasHoldem"], path: "Tests/TestKitTests")
        ,
        .executableTarget(name: "TestKitCLI", dependencies: ["TexasHoldemTestKit"], path: "Sources/TestKitCLI")
    ]
)
