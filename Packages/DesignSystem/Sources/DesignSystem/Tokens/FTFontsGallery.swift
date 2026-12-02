import SwiftUI

// The FTFonts gallery. FTFonts itself lives in the DesignFonts target so the
// Watch app can use it; its preview needs FTColors, so it lives here.

#if DEBUG
private struct FTFontRow: Identifiable {
    var id: String { name }
    let name: String
    let regular: Font
    let semibold: Font
    let bold: Font
}

private let ftFontRows: [FTFontRow] = [
    FTFontRow(name: "largeTitle", regular: FTFonts.largeTitle, semibold: FTFonts.largeTitleSemibold, bold: FTFonts.largeTitleBold),
    FTFontRow(name: "title", regular: FTFonts.title, semibold: FTFonts.titleSemibold, bold: FTFonts.titleBold),
    FTFontRow(name: "title2", regular: FTFonts.title2, semibold: FTFonts.title2Semibold, bold: FTFonts.title2Bold),
    FTFontRow(name: "title3", regular: FTFonts.title3, semibold: FTFonts.title3Semibold, bold: FTFonts.title3Bold),
    FTFontRow(name: "headline", regular: FTFonts.headline, semibold: FTFonts.headlineSemibold, bold: FTFonts.headlineBold),
    FTFontRow(name: "subheadline", regular: FTFonts.subheadline, semibold: FTFonts.subheadlineSemibold, bold: FTFonts.subheadlineBold),
    FTFontRow(name: "body", regular: FTFonts.body, semibold: FTFonts.bodySemibold, bold: FTFonts.bodyBold),
    FTFontRow(name: "callout", regular: FTFonts.callout, semibold: FTFonts.calloutSemibold, bold: FTFonts.calloutBold),
    FTFontRow(name: "footnote", regular: FTFonts.footnote, semibold: FTFonts.footnoteSemibold, bold: FTFonts.footnoteBold),
    FTFontRow(name: "caption", regular: FTFonts.caption, semibold: FTFonts.captionSemibold, bold: FTFonts.captionBold),
    FTFontRow(name: "caption2", regular: FTFonts.caption2, semibold: FTFonts.caption2Semibold, bold: FTFonts.caption2Bold),
]

private struct FTFontsPreviewHost: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("128").font(FTFonts.heroNumber)
                Text("heroNumber").font(FTFonts.caption)
                ForEach(ftFontRows) { row in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(row.name).font(row.regular)
                        Text("\(row.name)Semibold").font(row.semibold)
                        Text("\(row.name)Bold").font(row.bold)
                    }
                }
            }
            .foregroundStyle(FTColors.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .background(FTColors.background)
    }
}
#Preview("Dark") {
    FTFontsPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    FTFontsPreviewHost()
        .preferredColorScheme(.light)
}
#endif
