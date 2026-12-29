import SwiftUI

/// Typography tokens, named after Apple's text styles, each with semibold and
/// bold variants — the only source of fonts in the app.
public enum FTFonts {
    public static let largeTitle = Font.largeTitle
    public static let largeTitleSemibold = Font.largeTitle.weight(.semibold)
    public static let largeTitleBold = Font.largeTitle.weight(.bold)

    public static let title = Font.title
    public static let titleSemibold = Font.title.weight(.semibold)
    public static let titleBold = Font.title.weight(.bold)

    public static let title2 = Font.title2
    public static let title2Semibold = Font.title2.weight(.semibold)
    public static let title2Bold = Font.title2.weight(.bold)

    public static let title3 = Font.title3
    public static let title3Semibold = Font.title3.weight(.semibold)
    public static let title3Bold = Font.title3.weight(.bold)

    public static let headline = Font.headline
    public static let headlineSemibold = Font.headline.weight(.semibold)
    public static let headlineBold = Font.headline.weight(.bold)

    public static let subheadline = Font.subheadline
    public static let subheadlineSemibold = Font.subheadline.weight(.semibold)
    public static let subheadlineBold = Font.subheadline.weight(.bold)

    public static let body = Font.body
    public static let bodySemibold = Font.body.weight(.semibold)
    public static let bodyBold = Font.body.weight(.bold)

    public static let callout = Font.callout
    public static let calloutSemibold = Font.callout.weight(.semibold)
    public static let calloutBold = Font.callout.weight(.bold)

    public static let footnote = Font.footnote
    public static let footnoteSemibold = Font.footnote.weight(.semibold)
    public static let footnoteBold = Font.footnote.weight(.bold)

    public static let caption = Font.caption
    public static let captionSemibold = Font.caption.weight(.semibold)
    public static let captionBold = Font.caption.weight(.bold)

    public static let caption2 = Font.caption2
    public static let caption2Semibold = Font.caption2.weight(.semibold)
    public static let caption2Bold = Font.caption2.weight(.bold)

    /// One number that owns the screen, read at arm's length: the live
    /// heart rate on the cardio session. A fixed 84 pt, bold; it doesn't
    /// follow the text-size setting, because it already fills its gauge.
    public static let heroNumber = Font.system(size: 84, weight: .bold)

    /// The number a card is about, read mid-workout at a glance: an AMRAP's
    /// countdown and its rounds. A fixed 56 pt, bold, for the same reason as
    /// `heroNumber`.
    public static let cardNumber = Font.system(size: 56, weight: .bold)
}
