// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// Taps through the app, then puts the widget on a Home Screen and uses it. Pictures go to /tmp/shots on the Mac.
import XCTest

final class AppTests: XCTestCase {
    let app = XCUIApplication()
    let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    override func setUp() { continueAfterFailure = true }

    func picture(_ name: String) {
        let pad = UIDevice.current.userInterfaceIdiom == .pad ? "ipad-" : ""
        try? FileManager.default.createDirectory(atPath: "/tmp/shots", withIntermediateDirectories: true)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/shots/\(pad)\(name).png"))
    }
    func tree(_ name: String) { try? home.debugDescription.write(toFile: "/tmp/shots/\(name).txt", atomically: true, encoding: .utf8) }
    @discardableResult func tap(_ element: XCUIElement, _ what: String, wait: Double = 8) -> Bool {
        guard element.waitForExistence(timeout: wait) else { XCTFail("Not found: \(what)"); return false }
        element.tap()
        return true
    }

    func test1App() {
        app.launch()
        tap(app.buttons["Open"], "Open")
        XCTAssert(app.buttons["Send a wish"].waitForExistence(timeout: 5), "The door did not open")
        sleep(1); picture("app-1-open")
        tap(app.buttons["Next day"], "Next day")
        XCTAssert(app.staticTexts["What's behind it?"].waitForExistence(timeout: 5), "The next door is not closed")
        tap(app.buttons["Day before"], "Day before")
        XCTAssert(app.buttons["Send a wish"].waitForExistence(timeout: 5), "The opened door was forgotten")
        for look in ["Embroidered", "Watercolor", "Sculpted", "Engraved"] { tap(app.buttons[look], look); sleep(1); picture("app-2-after-\(look)") }
        XCTAssert(app.buttons["Embroidered"].exists, "The looks do not come back around")

        tap(app.buttons["All doors"], "All doors"); sleep(1)
        tap(app.buttons["Pop the confetti"], "Pop the confetti"); picture("app-3-confetti")
        XCTAssert(app.buttons["Close all"].waitForExistence(timeout: 8), "The doors did not all open")
        sleep(4); picture("app-4-all-open")
        tap(app.buttons["Close all"], "Close all")
        XCTAssert(app.buttons["Pop the confetti"].waitForExistence(timeout: 5), "The doors did not close")
        tap(app.buttons.matching(NSPredicate(format: "label CONTAINS 'Rubber Ducky Day'")).firstMatch, "Rubber Ducky Day on the wall")
        XCTAssert(app.staticTexts["Rubber Ducky Day"].waitForExistence(timeout: 5), "The wall did not open the ducky")

        tap(app.buttons["Send a wish"], "Send a wish")
        tap(app.buttons["Send it"], "Send it"); sleep(4); picture("app-5-share")
        app.terminate(); app.launch()
        tap(app.buttons["All doors"], "All doors again")
        // In and out of the wall, 6 times. One tap can miss while a slow simulator still draws the zoom, but a second one must always land.
        let duck = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Rubber Ducky Day'")).firstMatch
        var taps: [Int] = []
        for round in 1...6 {
            if round > 1 { tap(app.buttons["All doors"], "All doors, round \(round)") }
            sleep(UInt32(round % 3))
            var n = 0
            repeat { n += 1; tap(duck, "Rubber Ducky Day, round \(round)") } while !app.buttons["Nearby"].waitForExistence(timeout: 6) && n < 3
            taps.append(n)
            XCTAssert(app.buttons["Nearby"].exists && n < 3, "The wall is stuck in round \(round)")
        }
        try? "taps needed: \(taps)".write(toFile: "/tmp/shots/listed-taps.txt", atomically: true, encoding: .utf8)
        tap(app.buttons["Nearby"], "Nearby")
        XCTAssert(XCUIApplication(bundleIdentifier: "com.apple.Maps").wait(for: .runningForeground, timeout: 20), "Maps did not open")
        picture("app-6-maps"); app.activate()
        tap(app.buttons["Deals"], "Deals")
        XCTAssert(XCUIApplication(bundleIdentifier: "com.apple.mobilesafari").wait(for: .runningForeground, timeout: 20), "Safari did not open")
        sleep(3); picture("app-7-deals")
    }

    /// The first tap on a wall that has just opened must count, each time that the app starts.
    func test0FirstTapOnTheWall() {
        try? FileManager.default.createDirectory(atPath: "/tmp/shots", withIntermediateDirectories: true)
        var landed: [Bool] = []
        for round in 1...8 {
            app.launch()
            tap(app.buttons["All doors"], "All doors, start \(round)"); sleep(1)
            let (now, then) = app.buttons["Close all"].exists ? ("Close all", "Pop the confetti") : ("Pop the confetti", "Close all")
            tap(app.buttons[now], now)
            landed.append(app.buttons[then].waitForExistence(timeout: 6))
            app.terminate()
        }
        try? "first taps: \(landed)".write(toFile: "/tmp/shots/listed-first.txt", atomically: true, encoding: .utf8)
        XCTAssert(!landed.contains(false), "A first tap was lost: \(landed)")
        app.launch(); tap(app.buttons["All doors"], "All doors at the end")
        if app.buttons["Close all"].waitForExistence(timeout: 3) { app.buttons["Close all"].tap() }
    }

    /// Adds one size from the widget gallery. `swipes` is how many pages along that size is.
    func add(_ size: String, swipes: Int) -> Bool {
        XCUIDevice.shared.press(.home); sleep(1); XCUIDevice.shared.press(.home); sleep(2)
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.72)).press(forDuration: 2.5); sleep(1)
        let edit = home.buttons["Edit"]
        if !edit.waitForExistence(timeout: 4) {
            let menu = home.buttons["Edit Home Screen"]
            if menu.exists { menu.tap() }
        }
        guard tap(edit, "Edit on the Home Screen") else { tree("tree-edit-\(size)"); picture("fail-edit-\(size)"); return false }
        guard tap(home.buttons["Add Widget"], "Add Widget in the menu") else { tree("tree-menu-\(size)"); picture("fail-menu-\(size)"); return false }
        let search = home.searchFields.firstMatch
        guard tap(search, "The gallery's search") else { tree("tree-gallery-\(size)"); picture("fail-gallery-\(size)"); return false }
        search.typeText("What Day"); sleep(3); picture("gallery-\(size)")
        let row = home.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'What Day?' AND elementType != %d", XCUIElement.ElementType.icon.rawValue)).firstMatch
        // A new simulator can take a while to list a widget that was just installed. Search again, and note how long it took.
        let start = Date()
        for _ in 0..<12 where !row.waitForExistence(timeout: 5) {
            if home.buttons["Clear text"].exists { home.buttons["Clear text"].tap() } else { search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 8)) }
            search.typeText("What Day")
        }
        try? "\(row.exists) after \(Int(Date().timeIntervalSince(start))) s".write(toFile: "/tmp/shots/listed-\(size).txt", atomically: true, encoding: .utf8)
        picture("gallery-\(size)")
        guard tap(row, "What Day? in the gallery") else { tree("tree-row-\(size)"); return false }
        sleep(3)
        for _ in 0..<swipes { home.swipeLeft(); sleep(1) }
        picture("choose-\(size)")
        guard tap(home.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Widget'")).firstMatch, "Add Widget for \(size)") else { tree("tree-add-\(size)"); return false }
        sleep(2)
        if home.buttons["Done"].exists { home.buttons["Done"].tap() } else { XCUIDevice.shared.press(.home) }
        sleep(4); picture("home-\(size)"); tree("tree-home-\(size)")
        return true
    }

    func test2SmallWidget() {
        app.launch(); sleep(2)
        guard add("small", swipes: 0) else { return }
        tap(home.buttons["Open"].firstMatch, "Open in the small widget"); sleep(4); picture("small-open"); tree("tree-small-open")
        tap(home.buttons["Wish"].firstMatch, "Wish in the small widget")
        XCTAssert(app.wait(for: .runningForeground, timeout: 15), "Wish did not open the app")
        XCTAssert(app.buttons["Send it"].waitForExistence(timeout: 10), "Wish opened the app, but not the wish")
        picture("small-wish")
        XCUIDevice.shared.press(.home); sleep(2)
        tap(home.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Find '")).firstMatch, "Nearby in the small widget")
        XCTAssert(XCUIApplication(bundleIdentifier: "com.apple.Maps").wait(for: .runningForeground, timeout: 20), "Nearby in the small widget did not reach Maps")
        XCUIDevice.shared.press(.home); sleep(2)
        tap(home.buttons["Look for deals"].firstMatch, "Deals in the small widget")
        XCTAssert(XCUIApplication(bundleIdentifier: "com.apple.mobilesafari").wait(for: .runningForeground, timeout: 20), "Deals in the small widget did not reach Safari")
    }

    func test3LargeWidget() {
        app.launch(); sleep(2)
        guard add("large", swipes: 2) else { return }
        tap(home.buttons["Next day"].firstMatch, "Next day in the large widget"); sleep(3)
        if home.buttons["Open"].firstMatch.exists { home.buttons["Open"].firstMatch.tap(); sleep(3) }
        picture("large-next-open")
        tap(home.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Change the look'")).firstMatch, "Brush in the large widget"); sleep(4); picture("large-brush")
        let wish = home.descendants(matching: .any).matching(NSPredicate(format: "label == 'Send a wish'")).firstMatch
        tap(wish, "Send a wish in the large widget")
        XCTAssert(app.wait(for: .runningForeground, timeout: 15) && app.buttons["Send it"].waitForExistence(timeout: 10), "Send a wish in the large widget did not open the wish")
    }

    func test4MediumWidget() {
        app.launch(); sleep(2)
        guard add("medium", swipes: 1) else { return }
        tree("tree-medium")
    }
}
