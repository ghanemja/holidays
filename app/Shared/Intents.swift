// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// What a tap on the widget does. WidgetKit draws the widget again after each one.
import AppIntents
import Foundation

struct OpenDoor: AppIntent {
    static let title: LocalizedStringResource = "Open the door"
    static let isDiscoverable = false
    @Parameter(title: "Day") var day: String
    init() {}
    init(_ day: Day) { self.day = day.id }
    func perform() async throws -> some IntentResult {
        guard let door = Day.with(id: day) else { return .result() }
        if Store.isOpen(door) { Store.poke = Store.poke % 2 + 1 } else { Store.choose(door); Store.open([door]) }
        return .result()
    }
}

struct StepDay: AppIntent {
    static let title: LocalizedStringResource = "Go to another day"
    static let isDiscoverable = false
    @Parameter(title: "Days") var by: Int
    init() {}
    init(by: Int) { self.by = by }
    func perform() async throws -> some IntentResult { Store.step(by); return .result() }
}

struct ChangeLook: AppIntent {
    static let title: LocalizedStringResource = "Change the look"
    static let isDiscoverable = false
    func perform() async throws -> some IntentResult { Store.look = Store.look.next; return .result() }
}

/// Opens the app at a wish, a map or the deals. It runs in the app, so this file belongs to both targets.
struct OpenInApp: AppIntent {
    static let title: LocalizedStringResource = "Open in the app"
    static let isDiscoverable = false
    static let openAppWhenRun = true
    @Parameter(title: "Link") var link: String
    init() {}
    init(_ route: Route, _ day: Day) { link = route.url(day).absoluteString }
    @MainActor func perform() async throws -> some IntentResult {
        Store.pending = URL(string: link)
        NotificationCenter.default.post(name: Store.wentPending, object: nil)
        return .result()
    }
}
