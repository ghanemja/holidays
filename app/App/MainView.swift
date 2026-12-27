// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// One screen: today's door in front, or every door at once.
import SwiftUI
import WidgetKit

struct MainView: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var still
    @Namespace private var space
    @State private var days = Day.upcoming()
    @State private var at = 0
    @State private var look = Store.look
    @State private var opened = Store.opened
    @State private var poke = 0
    @State private var far = false
    @State private var wish: Day?
    @State private var popped: Date?
    @State private var settled = Date.distantPast

    private var ink: Color { far || days.isEmpty ? Color(hex: "2F4430") : days[at].inkColor(look) }
    private var wall: Color { far || days.isEmpty ? Color(hex: "EFE9DC") : days[at].wall(look) }

    var body: some View {
        GeometryReader { geo in
            if days.isEmpty { Text("The doors are missing from this build.").frame(maxWidth: .infinity, maxHeight: .infinity) }
            else if far { allDoors(geo.size).transition(.opacity) }
            else { oneDoor(geo.size).transition(.opacity) }
        }
        .foregroundStyle(ink)
        .background(wall.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, alignment: .trailing) { ProducerTag().padding(.trailing, 14) }
        .overlay { if let popped { Confetti(start: popped).id(popped) } }
        .animation(still ? nil : .easeInOut(duration: 0.35), value: at)
        .sheet(item: $wish) { WishSheet(day: $0, look: look) }
        .onOpenURL(perform: follow)
        .task(id: look) { await Sheet.prepare(look) }
        #if DEBUG
        .task {   // for the build test: SCREEN=wall/0113 opens that screen, with POP=1 every door opens too
            let test = ProcessInfo.processInfo.environment
            if let screen = test["SCREEN"], let url = URL(string: "nationalwhatday://\(screen)") { follow(url) }
            if test["OPEN"] != nil { open(days) }
            if test["POP"] != nil { try? await Task.sleep(for: .seconds(3)); wave() }
        }
        #endif
        .onChange(of: phase) { _, now in if now == .active { refresh(); arrive() } }   // the widget may have changed things
        .onReceive(NotificationCenter.default.publisher(for: Store.wentPending)) { _ in arrive() }
    }

    // MARK: one door
    @ViewBuilder private func oneDoor(_ size: CGSize) -> some View {
        let wide = size.width > size.height * 1.15, ratio: CGFloat = 342 / 358
        let side = wide ? min((size.height - 24) * ratio, size.width * 0.5) : min(size.width - 28, (size.height - 236) * ratio, 640)
        let layout = wide ? AnyLayout(HStackLayout(spacing: 32)) : AnyLayout(VStackLayout(spacing: 16))
        layout {
            Button(action: tap) { DoorArt(day: days[at], look: look, open: isOpen, poke: poke, place: .page, size: CGSize(width: side, height: side / ratio)) }
                .buttonStyle(.plain).clipShape(.rect(cornerRadius: side * 27 / 342)).matchedGeometryEffect(id: days[at].id, in: space)
            words
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    /// Asks what this view remembers, not the store, so that the view draws again when a door opens.
    private func isOpen(_ day: Day) -> Bool { opened.contains(Store.key(day)) }
    private var isOpen: Bool { isOpen(days[at]) }
    private var words: some View {
        let day = days[at]
        return VStack(spacing: 6) {
            Text(day.next().formatted(.dateTime.weekday(.wide).month(.wide).day())).font(.brand(17))
            Text(isOpen ? day.name : "What's behind it?").font(.brand(28, .bold, like: .title)).lineLimit(1).minimumScaleFactor(0.6)
            HStack(spacing: 14) {
                round("chevron.left", "Day before") { step(-1) }
                Button { isOpen ? (wish = day) : tap() } label: {
                    Text(isOpen ? "Send a wish" : "Open").font(.brand(17, .semibold)).foregroundStyle(wall).frame(width: 160, height: 46).background(ink, in: .capsule)
                }
                round("chevron.right", "Next day") { step(1) }
            }
            .padding(.top, 8)
            HStack(spacing: 4) {
                tool("paintbrush", look.title, changeLook)
                if isOpen {
                    tool("mappin", "Nearby") { openURL(day.mapsURL) }
                    tool("ticket", "Deals") { openURL(day.dealsURL) }
                }
                tool("square.grid.3x3", "All doors") { zoom(true) }
            }
        }
        .buttonStyle(.plain).frame(maxWidth: 420)
    }
    private func round(_ icon: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: icon).fontWeight(.bold).frame(width: 46, height: 46).background(ink.opacity(0.12), in: .circle) }.accessibilityLabel(label)
    }
    private func tool(_ icon: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) { Image(systemName: icon).font(.title3).frame(height: 24); Text(label).font(.brand(13, .semibold, like: .footnote)).lineLimit(1).fixedSize() }
                .frame(minWidth: 72, minHeight: 50).contentShape(.rect)
        }
    }

    // MARK: every door
    @ViewBuilder private func allDoors(_ size: CGSize) -> some View {
        let gap: CGFloat = 5, room = CGSize(width: size.width - 24, height: size.height - 116)
        let columns = bestColumns(room, gap), rows = Int((Double(days.count) / Double(columns)).rounded(.up))
        let side = tile(room, columns, rows, gap)
        VStack(spacing: 10) {
            Text("National What Day?").font(.brand(28, .bold, like: .title))
            HStack(spacing: 8) {
                bar(allOpen ? "Close all" : "Pop the confetti", widest: "Pop the confetti", filled: true, wave)
                bar(look.title, widest: "Embroidered", filled: false, changeLook)
                bar("Today", widest: "Today", filled: false) { at = 0; zoom(false) }
            }
            VStack(spacing: gap) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: gap) {
                        ForEach(row * columns..<min((row + 1) * columns, days.count), id: \.self) { i in
                            Button { at = i; open([days[i]]); zoom(false) } label: {
                                WallTile(day: days[i], look: look, open: isOpen(days[i]), delay: still ? 0 : Double(i) * 0.012)
                                    .frame(width: side, height: side * 358 / 342).clipShape(.rect(cornerRadius: side * 27 / 342))
                            }
                            .matchedGeometryEffect(id: days[i].id, in: space)
                            .accessibilityLabel("\(days[i].next().formatted(.dateTime.month(.wide).day())), \(days[i].name)")
                        }
                    }
                }
            }
            .frame(maxHeight: .infinity)
        }
        .buttonStyle(.plain).frame(maxWidth: .infinity).padding(.top, 6)
    }
    private func bar(_ label: String, widest: String, filled: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            // as wide as its longest word, so that the row stays still when the word changes
            Text(widest).hidden().overlay { Text(label).fixedSize() }.font(.brand(16, .semibold, like: .callout)).lineLimit(1).foregroundStyle(filled ? wall : ink)
                .padding(.horizontal, 13).frame(height: 44).background(filled ? ink : ink.opacity(0.12), in: .capsule)
        }
    }
    private func tile(_ room: CGSize, _ columns: Int, _ rows: Int, _ gap: CGFloat) -> CGFloat {
        max(8, min((room.width - gap * CGFloat(columns - 1)) / CGFloat(columns), (room.height - gap * CGFloat(rows - 1)) / CGFloat(rows) * 342 / 358))
    }
    private func bestColumns(_ room: CGSize, _ gap: CGFloat) -> Int {
        (1...max(1, days.count)).max { a, b in
            func side(_ c: Int) -> CGFloat { tile(room, c, Int((Double(days.count) / Double(c)).rounded(.up)), gap) }
            return side(a) < side(b)
        } ?? 1
    }

    // MARK: what the controls do
    private var allOpen: Bool { days.allSatisfy(isOpen) }
    private func tap() { if isOpen { poke = poke % 2 + 1 } else { open([days[at]]) } }
    private func open(_ list: [Day]) { Store.open(list); save() }
    private func step(_ by: Int) { at = (at + by + days.count) % days.count; poke = 0 }
    private func changeLook() { look = look.next; Store.look = look; save() }
    private func wave() { if allOpen { Store.closeAll() } else { Store.open(days); if !still { popped = .now } }; save() }
    /// A tap while the last zoom is still moving waits for it to land.
    private func zoom(_ out: Bool) {
        poke = 0
        let wait = max(0, settled.timeIntervalSinceNow)
        settled = .now.addingTimeInterval(wait + (still ? 0 : 0.75))
        DispatchQueue.main.asyncAfter(deadline: .now() + wait) { withAnimation(still ? nil : .smooth(duration: 0.7)) { far = out } }
    }
    private func save() { opened = Store.opened; WidgetCenter.shared.reloadAllTimelines() }
    private func refresh() {
        let front = days.indices.contains(at) ? days[at].id : nil, wasToday = at == 0
        days = Day.upcoming(); look = Store.look; opened = Store.opened
        at = wasToday ? 0 : days.firstIndex { $0.id == front } ?? 0
    }
    private func arrive() { if let url = Store.pending { Store.pending = nil; follow(url) } }
    private func follow(_ url: URL) {
        guard let (route, day) = Route.read(url) else { return }
        refresh(); at = days.firstIndex(of: day) ?? 0; far = route == .wall
        switch route {
        case .wish: wish = day
        case .near: openURL(day.mapsURL)
        case .deals: openURL(day.dealsURL)
        case .door, .wall: break
        }
    }
}
