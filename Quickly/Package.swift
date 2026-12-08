// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Quickly",
    platforms: [.macOS(.v14)],
    targets: [
        .target(
            name: "QuicklyCore",
            path: "Sources/QuicklyCore"
        ),
        .executableTarget(
            name: "Quickly",
            dependencies: ["QuicklyCore"],
            path: "Sources/Quickly",
            exclude: ["Info.plist"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("Carbon"),
            ]
        ),
        .executableTarget(
            name: "QuicklyCoreSelfTest",
            dependencies: ["QuicklyCore"],
            path: "Sources/QuicklyCoreSelfTest"
        ),
    ]
)