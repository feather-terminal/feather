// swift-tools-version: 6.1
import PackageDescription

let commandLineToolsFrameworks = "/Library/Developer/CommandLineTools/Library/Developer/Frameworks"
let commandLineToolsLibraries = "/Library/Developer/CommandLineTools/Library/Developer/usr/lib"

let leafTargetsWithNoDependenciesOnOtherFeatherModules: [Target] = [
    .target(
        name: "Runtime",
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"]),
            .unsafeFlags(["-strict-concurrency=complete"]),
            .enableUpcomingFeature("ExistentialAny")
        ]
    ),
    .target(
        name: "Tuning",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug)), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "Confirmations",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug)), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "SidebarModel",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug)), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "UIFontPreference",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"], .when(configuration: .debug)), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "Shortcuts",
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
    .target(
        name: "AgentModel",
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
]

let agentSessionDetectionTargets: [Target] = [
    .target(
        name: "AgentSessions",
        dependencies: ["AgentModel"],
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
]

let tabTargets: [Target] = [
    .target(
        name: "TabModel",
        dependencies: ["AgentModel", "Tuning"],
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
    .target(
        name: "TabController",
        dependencies: ["Runtime", "TabModel"],
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
]

let snapshotPersistenceAndBrowsingTargets: [Target] = [
    .target(
        name: "Snapshots",
        dependencies: ["AgentModel", "AgentSessions", "TabModel", "TabController", "Tuning", "Runtime", "Confirmations"],
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
]

let attentionAndOrchestrationTargets: [Target] = [
    .target(
        name: "Attention",
        dependencies: ["TabController", "TabModel", "Runtime", "Tuning"],
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
    .target(
        name: "Workspace",
        dependencies: [
            "Runtime", "Tuning", "Confirmations", "SidebarModel", "TabModel", "TabController", "Attention", "Snapshots"
        ],
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
]

let appKitFacingTargets: [Target] = [
    .target(
        name: "Terminal",
        dependencies: ["SwiftTerm"],
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
    .target(
        name: "Settings",
        dependencies: ["Shortcuts", "SidebarModel", "UIFontPreference", "Snapshots", "Tuning"],
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-enable-testing"], .when(configuration: .debug)),
            .unsafeFlags(["-warnings-as-errors"])
        ]
    ),
]

let applicationTargets: [Target] = [
    .executableTarget(
        name: "Feather",
        dependencies: [
            "Runtime", "Tuning", "Confirmations", "SidebarModel", "UIFontPreference", "Shortcuts",
            "AgentModel", "AgentSessions", "TabModel", "TabController", "Snapshots", "Attention", "Workspace",
            "Terminal", "Settings", "SwiftTerm"
        ],
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-warnings-as-errors"])]
    ),
]

let domainSpecificLanguageTestInfrastructureTargets: [Target] = [
    .target(
        name: "InstructionInput",
        path: "Tests/InstructionInput",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "Execution",
        dependencies: [
            "InstructionInput",
            "Runtime", "Tuning", "Confirmations", "SidebarModel", "UIFontPreference", "Shortcuts",
            "AgentModel", "AgentSessions", "TabModel", "TabController", "Snapshots", "Attention", "Workspace",
            "Terminal", "Settings", "SwiftTerm"
        ],
        path: "Tests/Execution",
        exclude: ["output"],
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "Instruction",
        dependencies: ["InstructionInput", "Execution"],
        path: "Tests/Instruction",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "InstructionRunner",
        dependencies: ["Instruction", "Execution"],
        path: "Tests/InstructionRunner",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "InstructionBuilder",
        dependencies: ["Instruction", "InstructionInput"],
        path: "Tests/InstructionBuilder",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "Fuzzing",
        dependencies: ["Instruction", "InstructionBuilder", "Execution"],
        path: "Tests/Fuzzing",
        swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-warnings-as-errors"])]
    ),
    .target(
        name: "TestCollections",
        dependencies: [
            "InstructionRunner", "InstructionBuilder", "Fuzzing"
        ],
        path: "Tests/TestCollections",
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-F", commandLineToolsFrameworks, "-enable-testing"]),
            .unsafeFlags(["-warnings-as-errors"])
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
            .unsafeFlags(["-F", commandLineToolsFrameworks]),
            .unsafeFlags(["-warnings-as-errors"])
        ],
        linkerSettings: [
            .unsafeFlags([
                "-F", commandLineToolsFrameworks,
                "-Xlinker", "-rpath", "-Xlinker", commandLineToolsFrameworks,
                "-Xlinker", "-rpath", "-Xlinker", commandLineToolsLibraries
            ])
        ]
    ),
]

let package = Package(
    name: "Feather",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/migueldeicaza/SwiftTerm.git", from: "1.99.5", traits: [])
    ],
    targets: leafTargetsWithNoDependenciesOnOtherFeatherModules
        + agentSessionDetectionTargets
        + tabTargets
        + snapshotPersistenceAndBrowsingTargets
        + attentionAndOrchestrationTargets
        + appKitFacingTargets
        + applicationTargets
        + domainSpecificLanguageTestInfrastructureTargets
)
