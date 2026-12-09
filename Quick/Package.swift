// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Quick",
    platforms: [.macOS(.v14)],
    targets: [
        .target(
            name: "QuickCore",
            path: "Sources/QuickCore"
        ),
        .executableTarget(
            name: "Quick",
            dependencies: ["QuickCore"],
            path: "Sources/Quick",
            exclude: ["Info.plist"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("Carbon"),
            ]
        ),
        .executableTarget(
            name: "QuickCoreSelfTest",
            dependencies: ["QuickCore"],
            path: "Sources/QuickCoreSelfTest"
        ),
    ]
)