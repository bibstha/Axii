// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AxiiGlossary",
    targets: [
        .target(name: "AxiiGlossary"),
        .testTarget(name: "AxiiGlossaryTests", dependencies: ["AxiiGlossary"]),
    ]
)
