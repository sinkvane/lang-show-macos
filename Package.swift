// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LanguageIndicator",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "LanguageIndicator", targets: ["LanguageIndicator"])
    ],
    targets: [
        .executableTarget(
            name: "LanguageIndicator",
            path: "Sources/LanguageIndicator"
        )
    ]
)
