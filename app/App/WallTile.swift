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

@MainActor enum Sheet {   // ten doors to a row, 200 x 209 each, in the order of Day.all
    static var look: Look?, sheets: [Bool: CGImage] = [:], tiles: [String: Image] = [:]
    static let index = Dictionary(uniqueKeysWithValues: Day.all.enumerated().map { ($1.id, $0) })
    /// Unpacks both pictures away from the screen, before the wall is asked for.
    static func prepare(_ look: Look) async {
        if self.look != look { self.look = look; sheets = [:]; tiles = [:] }
        for open in [false, true] where sheets[open] == nil {
            let sheet = await Task.detached(priority: .userInitiated) { load(look, open: open) }.value
            guard self.look == look else { return }
            if sheets[open] == nil { sheets[open] = sheet }
        }
    }
    /// A picture that is unpacked once. Cut from a packed one, each door would unpack the whole picture again.
    nonisolated private static func load(_ look: Look, open: Bool) -> CGImage? {
        guard let packed = UIImage(contentsOfFile: Art.folder.appending(path: "\(look.folder)/wall-\(open ? "open" : "closed").webp").path)?.cgImage,
              let space = CGColorSpace(name: CGColorSpace.sRGB),
              let page = CGContext(data: nil, width: packed.width, height: packed.height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                   bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else { return nil }
        page.draw(packed, in: CGRect(x: 0, y: 0, width: packed.width, height: packed.height))
        return page.makeImage()
    }
    static func tile(_ day: Day, _ look: Look, open: Bool) -> Image? {
        if self.look != look { self.look = look; sheets = [:]; tiles = [:] }
        let key = "\(day.id)\(open)"
        if let tile = tiles[key] { return tile }
        if sheets[open] == nil { sheets[open] = load(look, open: open) }
        guard let i = index[day.id], let cut = sheets[open]?.cropping(to: CGRect(x: i % 10 * 200, y: i / 10 * 209, width: 200, height: 209)) else { return nil }
        let tile = Image(decorative: cut, scale: 1)
        tiles[key] = tile
        return tile
    }
}
