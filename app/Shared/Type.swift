// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// The typeface: Figtree, SIL Open Font License (Shared/Fonts/OFL.txt).
import SwiftUI

extension Font {
    enum Cut: String { case regular = "Regular", semibold = "SemiBold", bold = "Bold" }
    /// For the app. It grows with the text size that the person chose.
    static func brand(_ size: CGFloat, _ cut: Cut = .regular, like style: TextStyle = .body) -> Font { .custom("Figtree-" + cut.rawValue, size: size, relativeTo: style) }
    /// For the widget, where the size follows the picture.
    static func brandFixed(_ size: CGFloat, _ cut: Cut = .regular) -> Font { .custom("Figtree-" + cut.rawValue, fixedSize: size) }
}
