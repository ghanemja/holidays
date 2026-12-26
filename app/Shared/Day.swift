// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// The list of days, and where their art lives.
import SwiftUI

struct Day: Decodable, Identifiable, Hashable {
    let id: String        // month and day, "0113"
    let art: String       // the folder of its art
    let name: String
    let short: String
    let near: String      // what to look for on a map
    let walls: [String]   // one wall color for each look
    let ink: String

    var month: Int { Int(id.prefix(2)) ?? 1 }
    var number: Int { Int(id.suffix(2)) ?? 1 }

    /// The next time this day comes around, today included.
    func next(from now: Date = .now) -> Date {
        let calendar = Calendar.gregorian
        let today = calendar.startOfDay(for: now)
        let year = calendar.component(.year, from: today)
        let date = calendar.date(from: DateComponents(year: year, month: month, day: number)) ?? today
        return date >= today ? date : calendar.date(from: DateComponents(year: year + 1, month: month, day: number)) ?? today
    }

    func wall(_ look: Look) -> Color { Color(hex: walls[look.rawValue]) }
    func inkColor(_ look: Look) -> Color { Color(hex: look == .engraved ? "1F2A44" : ink) }

    var wishURL: URL { URL(string: "https://ghanemja.github.io/holidays/wish/\(id < "0108" ? String(number) : id)/")! }
    func wishURL(_ look: Look) -> URL { wishURL.appending(queryItems: [URLQueryItem(name: "look", value: String(look.rawValue))]) }
    var greeting: String { id == "1225" ? "Merry Christmas!" : "Happy \(name)!" }
    var mapsURL: URL { Self.link("https://maps.apple.com/", "q", near) }
    var dealsURL: URL {
        let year = Calendar.gregorian.component(.year, from: next())
        return Self.link("https://www.google.com/search", "q", "\(name) deals \(year)")
    }
    private static func link(_ base: String, _ key: String, _ value: String) -> URL {
        URL(string: base)!.appending(queryItems: [URLQueryItem(name: key, value: value)])
    }

    /// Every finished day, in the order of the art.
    static let all: [Day] = {
        guard let data = try? Data(contentsOf: Art.folder.appending(path: "days.json")),
              let days = try? JSONDecoder().decode([Day].self, from: data) else { return [] }
        return days
    }()

    /// Every finished day, starting from today and going around the year.
    static func upcoming(from now: Date = .now) -> [Day] { all.sorted { $0.next(from: now) < $1.next(from: now) } }
    static func with(id: String) -> Day? { all.first { $0.id == id } }
}

enum Look: Int, CaseIterable {
    case sculpted, engraved, embroidered, watercolor
    var folder: String { String(describing: self) }
    var title: String { folder.capitalized }
    /// The looks whose art is in this build. The small test download has only one.
    static let ready = allCases.filter { FileManager.default.fileExists(atPath: Art.folder.appending(path: $0.folder).path) }
    var next: Look { Look.ready.firstIndex(of: self).map { Look.ready[($0 + 1) % Look.ready.count] } ?? .embroidered }
}

/// The app carries the art once. The widget sits inside the app, so it reads the same folder.
enum Art {
    static let folder: URL = {
        var bundle = Bundle.main.bundleURL
        if bundle.pathExtension == "appex" { bundle = bundle.deletingLastPathComponent().deletingLastPathComponent() }
        return bundle.appending(path: "Art")
    }()
    static func image(_ day: Day, _ look: Look, _ name: String) -> Image? { load("\(look.folder)/\(day.art)/\(name).webp") }
    static func load(_ path: String) -> Image? { UIImage(contentsOfFile: folder.appending(path: path).path).map(Image.init(uiImage:)) }
}

extension Calendar { static let gregorian: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = .autoupdatingCurrent; return c }() }

extension Color {
    init(hex: String) {
        let value = UInt32(hex, radix: 16) ?? 0
        self.init(red: Double(value >> 16 & 255) / 255, green: Double(value >> 8 & 255) / 255, blue: Double(value & 255) / 255)
    }
}
