// swift-tools-version: 5.8

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "DraftLine",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "DraftLine",
            targets: ["AppModule"],
            bundleIdentifier: "io.github.koiffish.draftline",
            teamIdentifier: "",
            displayVersion: "0.1",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .paper),
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [
                .pad
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)
