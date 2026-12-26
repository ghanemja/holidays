// National What Day? By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// Matte paper confetti for when every door opens at once.
import SwiftUI

struct Confetti: View {
    let start: Date
    private static let colors = ["C9473F", "DE9434", "EBC453", "4B8F62", "4781AE", "8765AE", "E3A6A0"].map(Color.init(hex:))
    static let length = 3.6

    /// The same number each time for the same piece, so that each frame agrees with the last.
    private func random(_ i: Int, _ salt: Int) -> Double { let v = sin(Double(i * 131 + salt * 977) * 12.9898) * 43758.5453; return v - v.rounded(.down) }

    var body: some View {
        TimelineView(.animation(paused: Date.now.timeIntervalSince(start) > Self.length)) { time in
            Canvas { canvas, size in
                let t = time.date.timeIntervalSince(start)
                guard t >= 0, t < Self.length else { return }
                for i in 0..<170 {
                    let drag = (1 - exp(-1.5 * t)) / 1.5, side: Double = i % 2 == 0 ? 0 : 1
                    let x = side * size.width + (side == 0 ? 1 : -1) * (0.2 + random(i, 1) * 1.5) * size.width * drag + sin(random(i, 2) * 6.3 + t * 4) * 6
                    let y = size.height * (0.8 - (0.8 + random(i, 3) * 1.2) * drag + 0.2 * t * t)
                    var piece = canvas
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .radians(random(i, 4) * 6.3 + (random(i, 5) - 0.5) * 11 * t))
                    piece.scaleBy(x: 1, y: cos(random(i, 6) * 6.3 + t * 7))
                    piece.opacity = min(1, (Self.length - t) * 2)
                    let w = 6 + random(i, 7) * 7, h = 4 + random(i, 8) * 9
                    piece.fill(Path(CGRect(x: -w / 2, y: -h / 2, width: w, height: h)), with: .color(Self.colors[i % Self.colors.count]))
                }
            }
        }
        .ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
    }
}
