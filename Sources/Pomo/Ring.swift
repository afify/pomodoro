import SwiftUI

/// A ring that empties as `remaining` goes from 1 to 0.
struct Ring: View {
    let remaining: Double
    let tint: Color
    let width: Double

    var body: some View {
        Circle().stroke(.white.opacity(0.16), lineWidth: width)
        Circle()
            .trim(from: 0, to: remaining)
            .stroke(tint, style: StrokeStyle(lineWidth: width, lineCap: .round))
            .rotationEffect(.degrees(-90))
    }
}
