// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "KNContactsPicker",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "KNContactsPicker",
            targets: ["KNContactsPicker"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "KNContactsPicker",
            dependencies: [],
            path: "Sources"
         ),
        .testTarget(
            name: "KNContactsPickerTests",
            dependencies: ["KNContactsPicker"],
            path: "Tests"
         )
    ],
    swiftLanguageVersions: [.v5]
)

