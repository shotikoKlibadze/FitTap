import SwiftUI

/// Where a `ChipPicker` sits, which decides how its closed chip looks.
public enum ChipPickerStyle {
    /// In a form, beside other fields: 36 pt, a faint fill.
    case field
    /// In a row of `Chip`s: their 40 pt height and their fill, so it lines
    /// up with them.
    case chip

    var height: CGFloat {
        switch self {
        case .field: 36
        case .chip: 40
        }
    }

    /// The closed chip's fill once something is chosen.
    var fill: Color {
        switch self {
        case .field: FTColors.secondary
        case .chip: FTColors.surface
        }
    }
}
