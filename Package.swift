// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "QRToClipboard",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "QRToClipboard", path: "Sources")
    ]
)
