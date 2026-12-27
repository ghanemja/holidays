// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// Send a friend a door to open. It works in any browser, so they do not need the app.
import SwiftUI

struct WishSheet: View {
    let day: Day, look: Look
    var body: some View {
        VStack(spacing: 18) {
            DoorArt(day: day, look: look, open: true, place: .page, size: CGSize(width: 220, height: 230)).clipShape(.rect(cornerRadius: 18))
            Text(day.greeting).font(.brand(28, .bold, like: .title)).multilineTextAlignment(.center)
            ShareLink(item: day.wishURL(look), message: Text("\(day.greeting) I left you a little surprise behind this door.")) {
                Text("Send it").font(.brand(17, .semibold)).foregroundStyle(day.wall(look)).frame(width: 190, height: 48).background(day.inkColor(look), in: .capsule)
            }
        }
        .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(day.inkColor(look))
        .presentationBackground(day.wall(look)).presentationDetents([.height(440)]).presentationDragIndicator(.visible)
    }
}

/// Janelle's producer tag.
struct ProducerTag: View {
    var body: some View {
        Menu {
            Link("Instagram: @janelle.builds", destination: URL(string: "https://www.instagram.com/janelle.builds/")!)
            Link("LinkedIn: Janelle Ghanem", destination: URL(string: "https://www.linkedin.com/in/janelle-ghanem/")!)
            Link("GitHub: ghanemja", destination: URL(string: "https://github.com/ghanemja")!)
        } label: {
            Label("janelle.builds", systemImage: "camera").font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
                .padding(.horizontal, 11).padding(.vertical, 6).background(Color(hex: "121216").opacity(0.5), in: .capsule)
        }
        .accessibilityLabel("More from Janelle: janelle.builds")
    }
}
