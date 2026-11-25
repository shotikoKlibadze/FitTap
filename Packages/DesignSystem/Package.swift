// swift-tools-version: 6.2
import PackageDescription

// FitTap's design system: tokens, generic components, view helpers. It knows
// nothing about the app's models — UI that needs them lives in the app.
// Compiler settings mirror the app target.
let package = Package(
    name: "DesignSystem",
    platforms: [.iOS("27.0"), .watchOS("27.0")],
    products: [
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        // Just the fonts, for the Watch app: the rest of the package is
        // iOS-only (UIKit colors, glass, shaders).
        .library(name: "DesignFonts", targets: ["DesignFonts"]),
    ],
    targets: [
        .target(
            name: "DesignFonts",
            swiftSettings: [
                .defaultIsolation(MainActor.self),
                .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
                .enableUpcomingFeature("InferIsolatedConformances"),
                .enableUpcomingFeature("MemberImportVisibility"),
            ],
        ),
        .target(
            name: "DesignSystem",
            dependencies: ["DesignFonts"],
            resources: [.process("Resources")],
            swiftSettings: [
                .defaultIsolation(MainActor.self),
                .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
                .enableUpcomingFeature("InferIsolatedConformances"),
                .enableUpcomingFeature("MemberImportVisibility"),
            ],
        ),
    ],
    swiftLanguageModes: [.v5],
)
