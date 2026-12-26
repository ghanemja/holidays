// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// Links from the widget into the app: nationalwhatday://wish/0113
import Foundation

enum Route: String {
    case door, wish, near, deals, wall
    func url(_ day: Day) -> URL { URL(string: "nationalwhatday://\(rawValue)/\(day.id)")! }
    static func read(_ url: URL) -> (Route, Day)? {
        guard url.scheme == "nationalwhatday", let route = Route(rawValue: url.host() ?? ""), let day = Day.with(id: url.lastPathComponent) else { return nil }
        return (route, day)
    }
}
