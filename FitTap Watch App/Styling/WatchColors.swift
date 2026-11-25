import DesignFonts
import SwiftUI

/// The Watch's colors: the dark values of the design system's `FTColors`,
/// which the Watch can't link (they adapt through UIKit, which watchOS
/// lacks). The Watch is always dark, so one value each. Keep these in step
/// with `FTColors`.
enum WatchColors {
    /// Empty days of the strip — `FTColors.background`, dark.
    static let background = Color(red: 18 / 255, green: 18 / 255, blue: 18 / 255)
    /// Cards and days with a workout — `FTColors.surface`, dark.
    static let surface = Color(red: 28 / 255, green: 28 / 255, blue: 30 / 255)
    /// `FTColors.textPrimary`, dark: the soft off-white.
    static let textPrimary = Color(white: 0.88)
    /// `FTColors.textSecondary`, dark.
    static let textSecondary = Color(white: 1, opacity: 0.42)
    /// Primary buttons — `FTColors.green`, dark.
    static let green = Color(red: 47 / 255, green: 90 / 255, blue: 70 / 255)
    /// Today's ring — `FTColors.greenAccent`, dark.
    static let greenAccent = Color(red: 111 / 255, green: 164 / 255, blue: 135 / 255)
    /// The missed-workout dot — `FTColors.red`, dark.
    static let red = Color(red: 160 / 255, green: 60 / 255, blue: 64 / 255)
    /// A planned dot with no workout color — `FTColors.separator`, dark.
    static let separator = Color(white: 1, opacity: 0.18)
    /// A failed set's ring and ✕, "Cancel Workout", the Hard effort pill —
    /// `FTColors.redAccent`, dark.
    static let redAccent = Color(red: 192 / 255, green: 86 / 255, blue: 91 / 255)
    /// The Medium effort pill — `FTColors.yellow`, dark.
    static let yellow = Color(red: 224 / 255, green: 193 / 255, blue: 136 / 255)
    /// A faint lift over a surface: the done-or-failed choice behind a set's
    /// check — `FTColors.secondary`, dark.
    static let secondary = Color(white: 1, opacity: 0.06)
    /// The unfilled bars of the session's progress row: white at 15%.
    static let railTrack = Color(white: 1, opacity: 0.15)
    /// Text and icons on a bright fill, such as a picked effort pill —
    /// `FTColors.textOnAccent`, dark.
    static let textOnAccent = Color(red: 14 / 255, green: 14 / 255, blue: 16 / 255)
}

#if DEBUG
private struct WatchColorsPreviewHost: View {
    private let swatches: [(String, Color)] = [
        ("background", WatchColors.background),
        ("surface", WatchColors.surface),
        ("textPrimary", WatchColors.textPrimary),
        ("textSecondary", WatchColors.textSecondary),
        ("green", WatchColors.green),
        ("greenAccent", WatchColors.greenAccent),
        ("red", WatchColors.red),
        ("separator", WatchColors.separator),
        ("redAccent", WatchColors.redAccent),
        ("yellow", WatchColors.yellow),
        ("secondary", WatchColors.secondary),
        ("textOnAccent", WatchColors.textOnAccent),
        ("railTrack", WatchColors.railTrack),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(swatches, id: \.0) { name, color in
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(color)
                            .stroke(WatchColors.separator, lineWidth: 1)
                            .frame(width: 36, height: 24)
                        Text(name)
                            .font(FTFonts.footnote)
                            .foregroundStyle(WatchColors.textPrimary)
                    }
                }
            }
        }
    }
}

#Preview("Dark") {
    WatchColorsPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WatchColorsPreviewHost()
        .preferredColorScheme(.light)
}
#endif
