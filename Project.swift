import Foundation
import ProjectDescription

let teamID = "MYKD6MLV98"
let parentBundleID = "me.nickaroot.peerx"
let clipBundleID = "me.nickaroot.peerx.Clip"
let deploymentTargets: DeploymentTargets = .iOS("17.0")
let destinations: Destinations = [.iPhone]
let marketingVersion = ProcessInfo.processInfo.environment["MARKETING_VERSION"] ?? "1.1"

let projectSettings: SettingsDictionary = [
    "DEVELOPMENT_TEAM": .string(teamID),
    "SWIFT_VERSION": "6.0",
    "SWIFT_APPROACHABLE_CONCURRENCY": "YES",
    "SWIFT_DEFAULT_ACTOR_ISOLATION": "MainActor",
    "SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY": "YES",
    "SWIFT_EMIT_LOC_STRINGS": "YES",
    "STRING_CATALOG_GENERATE_SYMBOLS": "YES",
    "LOCALIZATION_PREFERS_STRING_CATALOGS": "YES",
    "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS": "YES",
    "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
    "MARKETING_VERSION": .string(marketingVersion),
    "CURRENT_PROJECT_VERSION": "7",
    "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
    "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
]

let parentInfoPlist: [String: Plist.Value] = [
    "CFBundleLocalizations": .array([.string("en"), .string("ru")]),
    "CFBundleShortVersionString": "$(MARKETING_VERSION)",
    "CFBundleVersion": "$(CURRENT_PROJECT_VERSION)",
    "ITSAppUsesNonExemptEncryption": .boolean(false),
    "NSFaceIDUsageDescription": "PeerX uses Face ID to unlock your campus QR code.",
    "UIApplicationSupportsIndirectInputEvents": .boolean(true),
    "UILaunchScreen": .dictionary([:]),
    "UIStatusBarStyle": "UIStatusBarStyleDefault",
    "UISupportedInterfaceOrientations": .array([.string("UIInterfaceOrientationPortrait")]),
    "UIUserInterfaceStyle": "Dark",
]

let parent = Target.target(
    name: "PeerX",
    destinations: destinations,
    product: .app,
    bundleId: parentBundleID,
    deploymentTargets: deploymentTargets,
    infoPlist: .extendingDefault(with: parentInfoPlist),
    sources: ["PeerX/**"],
    resources: [
        "PeerX/Assets.xcassets",
        "PeerX/InfoPlist.xcstrings",
    ],
    entitlements: .file(path: "PeerX/PeerX.entitlements"),
    dependencies: [
        .package(product: "PeerXCore"),
        .target(name: "PeerXClip"),
    ],
    settings: .settings(base: [
        "ENABLE_APP_SANDBOX": "YES",
        "ENABLE_HARDENED_RUNTIME": "YES",
        "ENABLE_USER_SELECTED_FILES": "readonly",
        "REGISTER_APP_GROUPS": "YES",
    ])
)

let clipInfoPlist: [String: Plist.Value] = [
    "CFBundleDisplayName": "PeerX",
    "CFBundleLocalizations": .array([.string("en"), .string("ru")]),
    "CFBundleShortVersionString": "$(MARKETING_VERSION)",
    "CFBundleVersion": "$(CURRENT_PROJECT_VERSION)",
    "UIApplicationSupportsIndirectInputEvents": .boolean(true),
    "UILaunchScreen": .dictionary([:]),
    "UISupportedInterfaceOrientations": .array([.string("UIInterfaceOrientationPortrait")]),
    "UIUserInterfaceStyle": "Dark",
    "NSAppClip": .dictionary([
        "NSAppClipRequestEphemeralUserNotification": .boolean(false),
        "NSAppClipRequestLocationConfirmation": .boolean(false),
    ]),
]

let clip = Target.target(
    name: "PeerXClip",
    destinations: destinations,
    product: .appClip,
    bundleId: clipBundleID,
    deploymentTargets: deploymentTargets,
    infoPlist: .extendingDefault(with: clipInfoPlist),
    sources: ["PeerXClip/**"],
    resources: [
        "PeerXClip/Assets.xcassets",
        "PeerXClip/InfoPlist.xcstrings",
    ],
    entitlements: .file(path: "PeerXClip/PeerXClip.entitlements"),
    dependencies: [
        .package(product: "PeerXCore"),
    ]
)

let project = Project(
    name: "PeerX",
    options: .options(
        defaultKnownRegions: ["en", "ru", "Base"],
        developmentRegion: "en"
    ),
    packages: [
        .local(path: "PeerXCore"),
    ],
    settings: .settings(base: projectSettings),
    targets: [parent, clip]
)
