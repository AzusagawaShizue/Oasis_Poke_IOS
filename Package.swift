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
        .library(name: "TexasHoldemUI", targets: ["TexasHoldemUI"]) 
    ],
    targets: [
        .target(name: "TexasHoldem", path: "Sources/TexasHoldem"),
        .target(name: "TexasHoldemUI", dependencies: ["TexasHoldem"], path: "Sources/TexasHoldemUI"),
        .testTarget(name: "TexasHoldemTests", dependencies: ["TexasHoldem"], path: "Tests/TexasHoldemTests")
    ]
)
