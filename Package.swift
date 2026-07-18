// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Wycheproof",
    platforms: [
        .macOS(.v13),
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "Wycheproof",
            targets: ["Wycheproof"]
        )
    ],
    targets: [
        .target(
            name: "Wycheproof",
            resources: [
                .process("../../vendor/wycheproof/testvectors_v1")
            ]
        )
    ]
)
