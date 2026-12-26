// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// What the app and the widget both remember: opened doors, the look, and the day in front.
import Foundation

enum Store {
    /// Must match the App Group in both .entitlements files.
    static let group = "group.builds.janelle.nationalwhatday"
    private static let box = UserDefaults(suiteName: group) ?? .standard

    /// An opened door stays open for that year only, so it is new again next year.
    private static func key(_ day: Day) -> String { "\(Calendar.gregorian.component(.year, from: day.next()))-\(day.id)" }
    static var opened: Set<String> {
        get { Set(box.stringArray(forKey: "opened") ?? []) }
        set { box.set(Array(newValue), forKey: "opened") }
    }
    static func isOpen(_ day: Day) -> Bool { opened.contains(key(day)) }
    static func open(_ days: [Day]) { opened.formUnion(days.map(key)) }
    static func closeAll() { opened = [] }

    static var look: Look {
        get { (box.object(forKey: "look") as? Int).flatMap(Look.init(rawValue:)) ?? .embroidered }
        set { box.set(newValue.rawValue, forKey: "look") }
    }

    /// The day that the widget shows. A new day brings its own door.
    private static func stamp(_ now: Date) -> Double { Calendar.gregorian.startOfDay(for: now).timeIntervalSince1970 }
    static func current(_ now: Date = .now) -> Day? {
        if box.double(forKey: "chosenOn") == stamp(now), let id = box.string(forKey: "chosen"), let day = Day.with(id: id) { return day }
        return Day.upcoming(from: now).first
    }
    static func choose(_ day: Day) {
        box.set(day.id, forKey: "chosen")
        box.set(stamp(.now), forKey: "chosenOn")
        poke = 0
    }
    static func step(_ by: Int) {
        let days = Day.upcoming()
        guard !days.isEmpty, let now = current(), let i = days.firstIndex(of: now) else { return }
        choose(days[(i + by + days.count) % days.count])
    }
    /// Where a button in the small widget wants the app to go.
    static var pending: URL? {
        get { box.string(forKey: "pending").flatMap(URL.init(string:)) }
        set { box.set(newValue?.absoluteString, forKey: "pending") }
    }
    static let wentPending = Notification.Name("wentPending")
    static var poke: Int {
        get { box.integer(forKey: "poke") }
        set { box.set(newValue, forKey: "poke") }
    }
}
