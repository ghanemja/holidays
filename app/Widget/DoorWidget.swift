// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
import AppIntents
import SwiftUI
import WidgetKit

struct DoorEntry: TimelineEntry { let date: Date; let day: Day?; let look: Look; let open: Bool; let poke: Int }

struct DoorProvider: TimelineProvider {
    private func entry(_ date: Date) -> DoorEntry {
        let day = Store.current(date)
        return DoorEntry(date: date, day: day, look: Store.look, open: day.map(Store.isOpen) ?? false, poke: Store.poke)
    }
    func placeholder(in context: Context) -> DoorEntry { entry(.now) }
    func getSnapshot(in context: Context, completion: @escaping (DoorEntry) -> Void) {
        guard context.isPreview else { return completion(entry(.now)) }
        completion(DoorEntry(date: .now, day: Day.upcoming().first, look: .embroidered, open: true, poke: 0))   // the widget gallery
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<DoorEntry>) -> Void) {
        let midnight = Calendar.gregorian.date(byAdding: .day, value: 1, to: Calendar.gregorian.startOfDay(for: .now)) ?? .now.addingTimeInterval(86400)
        completion(Timeline(entries: [entry(.now), entry(midnight)], policy: .after(midnight.addingTimeInterval(60))))
    }
}

struct DoorWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: DoorEntry

    var body: some View {
        if let day = entry.day {
            switch family {
            case .accessoryCircular: circular(day)
            case .accessoryRectangular: rectangular(day)
            case .accessoryInline: Text(entry.open ? day.short : "Door \(day.number) is ready")
            default: HomeDoor(day: day, entry: entry, family: family).containerBackground(day.wall(entry.look), for: .widget)
            }
        } else { Text("Open the app to begin").containerBackground(.background, for: .widget) }
    }
    private func circular(_ day: Day) -> some View {
        VStack(spacing: 0) { Image(systemName: entry.open ? "door.left.hand.open" : "door.left.hand.closed").font(.title3); Text("\(day.number)").font(.headline) }
            .containerBackground(.clear, for: .widget)
    }
    private func rectangular(_ day: Day) -> some View {
        VStack(alignment: .leading) {
            Text(entry.open ? day.short : "Door \(day.number)").font(.headline).lineLimit(1)
            Text(entry.open ? day.next(from: entry.date).formatted(.dateTime.weekday().month().day()) : "Ready to open").font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading).containerBackground(.clear, for: .widget)
    }
}

/// The Home Screen sizes. The numbers are points in the size that each frame was drawn for.
private struct HomeDoor: View {
    let day: Day, entry: DoorEntry, family: WidgetFamily
    private var place: DoorPlace { family == .systemSmall ? .small : family == .systemMedium ? .medium : .large }
    private var ink: Color { day.inkColor(entry.look) }
    private var wall: Color { day.wall(entry.look) }

    var body: some View {
        GeometryReader { geo in
            let k = min(geo.size.width / place.size.width, geo.size.height / place.size.height)
            let left = (geo.size.width - place.size.width * k) / 2, top = (geo.size.height - place.size.height * k) / 2
            ZStack(alignment: .topLeading) {
                Button(intent: OpenDoor(day)) { DoorArt(day: day, look: entry.look, open: entry.open, poke: entry.poke, place: place, size: geo.size) }
                    .buttonStyle(.plain)
                ZStack(alignment: .topLeading) { controls(k) }.offset(x: left, y: top)
            }
        }
    }

    @ViewBuilder private func controls(_ k: CGFloat) -> some View {
        let date = day.next(from: entry.date)
        switch family {
        case .systemSmall:
            word(entry.open ? day.short : date.formatted(.dateTime.weekday().month().day()), 13, 20, 89, 122, 16, k)
            if entry.open {   // iOS gives links no tap in the small size, so these are buttons that open the app
                Button(intent: OpenInApp(.wish, day)) { pill("Wish", 52, 13, k) }.buttonStyle(.plain).offset(x: 15 * k, y: 108 * k)
                Button(intent: OpenInApp(.near, day)) { chip("mappin", "Find \(day.near) near me", k) }.buttonStyle(.plain).offset(x: 75 * k, y: 108 * k)
                Button(intent: OpenInApp(.deals, day)) { chip("ticket", "Look for deals", k) }.buttonStyle(.plain).offset(x: 115 * k, y: 108 * k)
            } else {
                Button(intent: OpenDoor(day)) { pill("Open", 122, 15, k) }.buttonStyle(.plain).offset(x: 20 * k, y: 108 * k)
            }
        case .systemMedium:
            if !entry.open { word(date.formatted(.dateTime.weekday().month().day()), 13, 149, 31, 88, 20, k, .regular) }
            word(entry.open ? day.short : "What's behind it?", 17, 149, 64, 165, 24, k)
            row(middle: 231.5, y: 96, width: 98, gap: 4, font: 13, k)
            if entry.open { finds(161, 25, 40, 0, k) }
            brush(241, 25, k); allDoors(282, 25, k)
        default:
            word(date.formatted(.dateTime.weekday(.wide).month(.wide).day()), 15, 40, 239, 262, 20, k, .regular)
            word(entry.open ? day.name : "What's behind it?", 20, 38, 257, 266, 24, k)
            row(middle: 171, y: 289, width: 120, gap: 16, font: 15, k)
            if entry.open { finds(270, 84, 0, 44, k) }
            brush(40, 40, k); allDoors(270, 40, k)
        }
    }
    private func word(_ text: String, _ size: CGFloat, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ k: CGFloat, _ weight: Font.Weight = .semibold) -> some View {
        Text(text).font(.system(size: size * k, weight: weight, design: .serif)).foregroundStyle(ink).lineLimit(1).minimumScaleFactor(0.65)
            .frame(width: w * k, height: h * k).offset(x: x * k, y: y * k).allowsHitTesting(false)
    }
    private func chip(_ icon: String, _ label: String, _ k: CGFloat) -> some View {
        Image(systemName: icon).font(.system(size: 14 * k, weight: .bold)).foregroundStyle(ink)
            .frame(width: 32 * k, height: 32 * k).background(wall.mix(with: ink, by: 0.12), in: .circle).accessibilityLabel(label)
    }
    private func pill(_ text: String, _ w: CGFloat, _ font: CGFloat, _ k: CGFloat) -> some View {
        Text(text).font(.system(size: font * k, weight: .semibold, design: .serif)).foregroundStyle(wall).lineLimit(1)
            .frame(width: w * k, height: 32 * k).background(ink, in: .capsule)
    }
    @ViewBuilder private func row(middle: CGFloat, y: CGFloat, width: CGFloat, gap: CGFloat, font: CGFloat, _ k: CGFloat) -> some View {
        Button(intent: StepDay(by: -1)) { chip("chevron.left", "Day before", k) }.buttonStyle(.plain).offset(x: (middle - width / 2 - gap - 32) * k, y: y * k)
        Group {
            if entry.open { Link(destination: Route.wish.url(day)) { pill("Send a wish", width, font, k) } }
            else { Button(intent: OpenDoor(day)) { pill("Open", width, font, k) }.buttonStyle(.plain) }
        }
        .offset(x: (middle - width / 2) * k, y: y * k)
        Button(intent: StepDay(by: 1)) { chip("chevron.right", "Next day", k) }.buttonStyle(.plain).offset(x: (middle + width / 2 + gap) * k, y: y * k)
    }
    @ViewBuilder private func finds(_ x: CGFloat, _ y: CGFloat, _ dx: CGFloat, _ dy: CGFloat, _ k: CGFloat) -> some View {
        Link(destination: Route.near.url(day)) { chip("mappin", "Find \(day.near) near me", k) }.offset(x: x * k, y: y * k)
        Link(destination: Route.deals.url(day)) { chip("ticket", "Look for deals", k) }.offset(x: (x + dx) * k, y: (y + dy) * k)
    }
    private func brush(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat) -> some View {
        Button(intent: ChangeLook()) { chip("paintbrush", "Change the look, now \(entry.look.title)", k) }.buttonStyle(.plain).offset(x: x * k, y: y * k)
    }
    private func allDoors(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat) -> some View {
        Link(destination: Route.wall.url(day)) { chip("calendar", "All doors", k) }.offset(x: x * k, y: y * k)
    }
}

@main
struct DoorWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DoorWidget", provider: DoorProvider()) { DoorWidgetView(entry: $0) }
            .configurationDisplayName("National What Day?")
            .description("A new door to open for each day's holiday.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline])
            .contentMarginsDisabled()
    }
}
