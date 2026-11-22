// swift-tools-version: 6.0
import PackageDescription

let commandLineToolsFrameworks = "/Library/Developer/CommandLineTools/Library/Developer/Frameworks"
let commandLineToolsLibraries = "/Library/Developer/CommandLineTools/Library/Developer/usr/lib"

let package = Package(
    name: "Feather",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/migueldeicaza/SwiftTerm.git", from: "1.2.0")
    ],
    targets: [
        .target(
            name: "FeatherCore",
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),
        .target(
            name: "FeatherTerminal",
            dependencies: ["SwiftTerm"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),
        .target(
            name: "FeatherSettings",
            dependencies: ["FeatherCore"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),
        .executableTarget(
            name: "Feather",
            dependencies: ["FeatherCore", "FeatherTerminal", "FeatherSettings", "SwiftTerm"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "FeatherCoreTests",
            dependencies: ["FeatherCore", "FeatherTerminal", "FeatherSettings"],
            path: "Tests/FeatherCoreTests",
            exclude: ["Fixtures", "output"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-F", commandLineToolsFrameworks, "-enable-testing"])
            ],
            linkerSettings: [
                .unsafeFlags(["-F", commandLineToolsFrameworks])
            ]
        ),
        .executableTarget(
            name: "FeatherCoreTestRunner",
            dependencies: ["FeatherCoreTests"],
            path: "Tests/FeatherCoreTestRunner",
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-F", commandLineToolsFrameworks])
            ],
            linkerSettings: [
                .unsafeFlags([
                    "-F", commandLineToolsFrameworks,
                    "-Xlinker", "-rpath", "-Xlinker", commandLineToolsFrameworks,
                    "-Xlinker", "-rpath", "-Xlinker", commandLineToolsLibraries
                ])
            ]
        )
    ]
)
