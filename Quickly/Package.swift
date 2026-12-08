// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Quickly",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "Quickly",
            path: "Sources/Quickly",
            exclude: ["Info.plist"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("Carbon"),
            ]
        ),
    ]
)