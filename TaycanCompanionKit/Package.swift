// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "TaycanCompanionKit",
    defaultLocalization: "en",
    platforms: [.iOS("26.0")],
    products: [
        .library(
            name: "TaycanCompanionWidgetKit",
            targets: ["TaycanCompanionDomain", "TaycanCompanionDesignSystem"]),
        .library(
            name: "TaycanCompanionKit",
            targets: [
                "TaycanCompanionDomain", "TaycanCompanionData", "TaycanCompanionMock",
                "FeatureCore",
                "FeatureSettings", "AppShell",
            ]),
    ],
    dependencies: [
        .package(url: "https://github.com/airbnb/lottie-spm.git", from: "4.5.0"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.0"),
    ],
    targets: [
        .target(name: "TaycanCompanionDomain"),
        .target(name: "TaycanCompanionData", dependencies: ["TaycanCompanionDomain"]),
        .target(name: "TaycanCompanionDesignSystem", resources: [.process("Shaders")]),
        .target(name: "TaycanCompanionResource", resources: [.process("Assets")]),
        .target(
            name: "TaycanCompanionMock", dependencies: ["TaycanCompanionDomain"],
            resources: [.copy("Resources/Fixtures")]),
        .target(
            name: "FeatureCore",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionDesignSystem", "TaycanCompanionResource",
                .product(name: "Lottie", package: "lottie-spm"),
            ]),
        .target(
            name: "FeatureGuides",
            dependencies: ["TaycanCompanionDomain", "TaycanCompanionDesignSystem", "FeatureCore"]),
        .target(
            name: "FeatureVehicle",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionDesignSystem", "TaycanCompanionResource",
                "FeatureCore",
            ]),
        .target(
            name: "FeatureCharging",
            dependencies: ["TaycanCompanionDomain", "TaycanCompanionDesignSystem", "FeatureCore"]),
        .target(
            name: "FeatureTrips",
            dependencies: ["TaycanCompanionDomain", "TaycanCompanionDesignSystem", "FeatureCore"]),
        .target(
            name: "FeatureMap",
            dependencies: ["TaycanCompanionDomain", "TaycanCompanionDesignSystem", "FeatureCore"]),
        .target(
            name: "FeatureSettings",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionDesignSystem", "TaycanCompanionResource",
                "FeatureCore",
            ]),
        .target(
            name: "AppShell",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionData", "TaycanCompanionMock",
                "TaycanCompanionDesignSystem", "TaycanCompanionResource", "FeatureCore",
                "FeatureGuides", "FeatureSettings", "FeatureVehicle", "FeatureCharging",
                "FeatureTrips", "FeatureMap",
            ]),
        .testTarget(name: "TaycanCompanionDomainTests", dependencies: ["TaycanCompanionDomain"]),
        .testTarget(
            name: "TaycanCompanionDataTests",
            dependencies: ["TaycanCompanionDomain", "TaycanCompanionData", "TaycanCompanionMock"]),
        .testTarget(
            name: "TaycanCompanionDesignSystemTests", dependencies: ["TaycanCompanionDesignSystem"]),
        .testTarget(
            name: "TaycanCompanionResourceTests", dependencies: ["TaycanCompanionResource"]),
        .testTarget(name: "TaycanCompanionMockTests", dependencies: ["TaycanCompanionMock"]),
        .testTarget(
            name: "FeatureCoreTests",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionData", "TaycanCompanionDesignSystem",
                "TaycanCompanionResource",
                "FeatureCore", .product(name: "Lottie", package: "lottie-spm"),
            ]),
        .testTarget(
            name: "FeatureGuidesTests",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionData", "FeatureCore", "FeatureGuides",
            ]),
        .testTarget(
            name: "FeatureVehicleTests",
            dependencies: ["TaycanCompanionDomain", "FeatureCore", "FeatureVehicle"]),
        .testTarget(
            name: "FeatureChargingTests",
            dependencies: ["TaycanCompanionDomain", "FeatureCore", "FeatureCharging"]),
        .testTarget(
            name: "FeatureTripsTests",
            dependencies: ["TaycanCompanionDomain", "FeatureCore", "FeatureTrips"]),
        .testTarget(
            name: "FeatureMapTests",
            dependencies: ["TaycanCompanionDomain", "FeatureCore", "FeatureMap"]),
        .testTarget(
            name: "FeatureSettingsTests",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionData", "FeatureCore", "FeatureSettings",
            ]),
        .testTarget(
            name: "TaycanCompanionSnapshotTests",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionData", "TaycanCompanionMock",
                "TaycanCompanionDesignSystem", "FeatureCore", "FeatureVehicle", "FeatureCharging",
                "FeatureTrips", "FeatureMap", "FeatureSettings", "AppShell",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ]),
        .testTarget(
            name: "AppShellTests",
            dependencies: [
                "TaycanCompanionDomain", "TaycanCompanionData", "TaycanCompanionMock",
                "FeatureCore",
                "AppShell",
            ]),
    ]
)
