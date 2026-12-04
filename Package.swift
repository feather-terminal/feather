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
        // MARK: - Leaves (zero dependencies on other Feather modules)

        .target(
            name: "Runtime",
            swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug))]
        ),
        .target(
            name: "Tuning",
            swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug))]
        ),
        .target(
            name: "Confirmations",
            swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug))]
        ),
        .target(
            name: "SidebarModel",
            swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug))]
        ),
        .target(
            name: "UIFontPreference",
            swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug))]
        ),
        .target(
            name: "Shortcuts",
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),
        .target(
            name: "AgentModel",
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),

        // MARK: - Agent session detection

        .target(
            name: "AgentSessions",
            dependencies: ["AgentModel"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),

        // MARK: - Tabs

        .target(
            name: "TabModel",
            dependencies: ["AgentModel", "Tuning"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),
        .target(
            name: "TabController",
            dependencies: ["Runtime", "TabModel"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),

        // MARK: - Snapshot persistence + browsing

        .target(
            name: "Snapshots",
            dependencies: ["AgentModel", "AgentSessions", "TabModel", "TabController", "Tuning", "Runtime", "Confirmations"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),

        // MARK: - Attention + orchestration

        .target(
            name: "Attention",
            dependencies: ["TabController", "TabModel", "Runtime", "Tuning"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),
        .target(
            name: "Workspace",
            dependencies: [
                "Runtime", "Tuning", "Confirmations", "SidebarModel", "TabModel", "TabController", "Attention", "Snapshots"
            ],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),

        // MARK: - AppKit-facing modules

        .target(
            name: "Terminal",
            dependencies: ["SwiftTerm"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),
        .target(
            name: "Settings",
            dependencies: ["Shortcuts", "SidebarModel", "UIFontPreference", "Snapshots", "Tuning"],
            swiftSettings: [
                .swiftLanguageMode(.v5),
                .unsafeFlags(["-enable-testing"], .when(configuration: .debug))
            ]
        ),

        // MARK: - The app

        .executableTarget(
            name: "Feather",
            dependencies: [
                "Runtime", "Tuning", "Confirmations", "SidebarModel", "UIFontPreference", "Shortcuts",
                "AgentModel", "AgentSessions", "TabModel", "TabController", "Snapshots", "Attention", "Workspace",
                "Terminal", "Settings", "SwiftTerm"
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),

        // MARK: - DSL test infrastructure

        .target(
            name: "InstructionInput",
            path: "Tests/InstructionInput",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "Execution",
            dependencies: [
                "InstructionInput",
                "Runtime", "Tuning", "Confirmations", "SidebarModel", "UIFontPreference", "Shortcuts",
                "AgentModel", "AgentSessions", "TabModel", "TabController", "Snapshots", "Attention", "Workspace",
                "Terminal", "Settings"
            ],
            path: "Tests/Execution",
            exclude: ["output"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "Instruction",
            dependencies: ["InstructionInput", "Execution"],
            path: "Tests/Instruction",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "InstructionRunner",
            dependencies: ["Instruction", "Execution"],
            path: "Tests/InstructionRunner",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "InstructionBuilder",
            dependencies: ["Instruction", "InstructionInput"],
            path: "Tests/InstructionBuilder",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "TestCollections",
            dependencies: [
                "Runtime", "Tuning", "Confirmations", "SidebarModel", "UIFontPreference", "Shortcuts",
                "AgentModel", "AgentSessions", "TabModel", "TabController", "Snapshots", "Attention", "Workspace",
                "Terminal", "Settings",
                "Execution", "InstructionRunner", "InstructionBuilder"
            ],
            path: "Tests/TestCollections",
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
            dependencies: ["TestCollections"],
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
