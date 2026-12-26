// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// A small door for the wall. All of them are cut from two pictures for each look, so the wall loads at once.
import SwiftUI

struct WallTile: View {
    let day: Day, look: Look, open: Bool, delay: Double
    var body: some View {
        ZStack {
            Sheet.tile(day, look, open: false)?.resizable()
            Sheet.tile(day, look, open: true)?.resizable().opacity(open ? 1 : 0).animation(.easeInOut(duration: 0.3).delay(delay), value: open)
        }
    }
}

@MainActor private enum Sheet {   // ten doors to a row, 200 x 209 each, in the order of Day.all
    static var look: Look?, sheets: [Bool: CGImage] = [:], tiles: [String: Image] = [:]
    static let index = Dictionary(uniqueKeysWithValues: Day.all.enumerated().map { ($1.id, $0) })
    static func tile(_ day: Day, _ look: Look, open: Bool) -> Image? {
        if self.look != look { self.look = look; sheets = [:]; tiles = [:] }
        let key = "\(day.id)\(open)"
        if let tile = tiles[key] { return tile }
        if sheets[open] == nil { sheets[open] = UIImage(contentsOfFile: Art.folder.appending(path: "\(look.folder)/wall-\(open ? "open" : "closed").webp").path)?.cgImage }
        guard let i = index[day.id], let cut = sheets[open]?.cropping(to: CGRect(x: i % 10 * 200, y: i / 10 * 209, width: 200, height: 209)) else { return nil }
        let tile = Image(decorative: cut, scale: 1)
        tiles[key] = tile
        return tile
    }
}
