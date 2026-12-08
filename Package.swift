// swift-tools-version: 6.4

import Foundation
import PackageDescription

let package = Package(
    name: "pointfreeco-swift-issue-reporting",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IssueReporting", targets: ["IssueReporting"]),
        .library(
            name: "IssueReportingTestSupport",
            type: ProcessInfo.processInfo.environment["OMIT_DYNAMIC_TEST_SUPPORT"] == nil ? .dynamic : nil,
            targets: ["IssueReportingTestSupport"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/test", branch: "main", traits: ["Text"]),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main", traits: [.defaults, "Loader"]),
    ],
    targets: [
        .target(
            name: "IssueReporting",
            dependencies: [
                .product(name: "Kernel Loader", package: "kernel")
            ]
        ),
        .target(
            name: "IssueReportingTestSupport",
            dependencies: [
                .product(name: "Test", package: "test"),
                .product(name: "Test Apple", package: "test"),
            ]
        ),
        .testTarget(
            name: "IssueReportingTests",
            dependencies: [
                "IssueReporting",
                "IssueReportingTestSupport",
            ]
        ),
        .testTarget(
            name: "IssueReportingTestsNoSupport",
            dependencies: [
                "IssueReporting"
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}

for target in package.targets where target.type == .test {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("ImmutableWeakCaptures"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        ]
}
