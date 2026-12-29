import SwiftUI

/// A toolbar slot: a glyph or a short word ("Edit"), and what its tap does.
public struct AppToolbarButton {
    enum Label {
        case icon(RoundButton.Icon)
        case text(String)
    }

    let label: Label
    /// The glyph's colour; nil keeps the bar's usual one.
    let tint: Color?
    let action: () -> Void

    /// `tint` colours the glyph when it should stand out from the other
    /// bar buttons — the yellow plus that creates something new.
    public init(_ icon: RoundButton.Icon, tint: Color? = nil, action: @escaping () -> Void) {
        label = .icon(icon)
        self.tint = tint
        self.action = action
    }

    /// A word instead of a glyph. Keep it to one short verb — the system
    /// glass capsule grows with it.
    public init(title: String, action: @escaping () -> Void) {
        label = .text(title)
        tint = nil
        self.action = action
    }
}
