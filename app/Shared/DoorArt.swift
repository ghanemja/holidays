// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// One door in its frame, built from its parts so that it can swing.
import SwiftUI
import WidgetKit

struct DoorPlace {
    let frame: String, size: CGSize   // the picture of the frame, and the size it was drawn for
    let x, sill, unit: CGFloat        // the middle of the doorway, its sill, and the scale
    static let small = DoorPlace(frame: "frame-small", size: CGSize(width: 162, height: 162), x: 84, sill: 78, unit: 48)
    static let medium = DoorPlace(frame: "frame-medium", size: CGSize(width: 342, height: 162), x: 94, sill: 127, unit: 76)
    static let large = DoorPlace(frame: "frame-large", size: CGSize(width: 342, height: 358), x: 192, sill: 210, unit: 142)
    static let page = DoorPlace(frame: "frame-large", size: CGSize(width: 342, height: 358), x: 185, sill: 279, unit: 178)
}

struct DoorArt: View {
    let day: Day, look: Look, open: Bool
    var poke = 0
    let place: DoorPlace
    let size: CGSize

    private var k: CGFloat { min(size.width / place.size.width, size.height / place.size.height) }
    private var tilt: Double { open && poke > 0 ? (poke % 2 == 1 ? 1 : -1) : 0 }

    var body: some View {
        let u = place.unit, x = place.x - u, y = place.sill - 1.4 * u, w = 1.72 * u, h = 1.6 * u
        ZStack(alignment: .topLeading) {
            picture(place.frame).frame(width: size.width, height: size.height)
            part("open", x, y, w, h).opacity(open ? 1 : 0).animation(.easeInOut(duration: 0.5), value: open)
            part("closed", x, y, w, h).opacity(open ? 0 : 1).animation(.easeOut(duration: 0.15), value: open)
            part("leaf", place.x - 0.38 * u, place.sill - 1.165 * u, 0.76 * u, 1.165 * u, turn: open ? 0.02 : 1)
                .opacity(open ? 0 : 1).animation(.easeInOut(duration: 0.5), value: open)
            part("thing", x, y, w, h, scale: open ? 1 : 0.4, angle: day.art == "07" ? 0 : tilt * 6)
                .opacity(open ? 1 : 0).animation(.bouncy(duration: 0.7), value: open).animation(.bouncy(duration: 0.7), value: poke)
            if day.art == "07" {   // the bobblehead
                part("head", place.x - 0.31 * u, place.sill - 0.92 * u, 0.72 * u, 0.72 * u, scale: open ? 1 : 0.4, angle: tilt * 11)
                    .opacity(open ? 1 : 0).animation(.bouncy(duration: 0.7), value: open).animation(.bouncy(duration: 0.7), value: poke)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .background(day.wall(look))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(open ? day.name : "Door \(day.number)")
    }

    @ViewBuilder private func picture(_ name: String) -> some View {
        if let image = Art.image(day, look, name) { image.resizable().widgetAccentedRenderingMode(.fullColor) } else { Color.clear }
    }
    private func part(_ name: String, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, turn: CGFloat = 1, scale: CGFloat = 1, angle: Double = 0) -> some View {
        picture(name)
            .frame(width: w * k, height: h * k)
            .scaleEffect(x: turn, y: 1, anchor: .leading)
            .scaleEffect(scale)
            .rotationEffect(.degrees(angle))
            .offset(x: x * k + (size.width - place.size.width * k) / 2, y: y * k + (size.height - place.size.height * k) / 2)
    }
}
