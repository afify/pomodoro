import AppKit

/// The menu bar ring. Green while you work; otherwise a template image, which
/// macOS colors to suit the bar.
enum RingIcon {
    private static let green = NSColor(srgbRed: 0.19, green: 0.75, blue: 0.40, alpha: 1)

    static func image(remaining: Double, working: Bool, paused: Bool) -> NSImage {
        let color = working ? green : .black
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            let center = NSPoint(x: rect.midX, y: rect.midY)
            let track = NSBezierPath()
            track.appendArc(withCenter: center, radius: 6.75, startAngle: 0, endAngle: 360)
            track.lineWidth = 2.5
            color.withAlphaComponent(0.35).setStroke()
            track.stroke()

            color.set()
            if remaining > 0 {
                let arc = NSBezierPath()
                arc.appendArc(withCenter: center, radius: 6.75, startAngle: 90,
                              endAngle: 90 - 360 * remaining, clockwise: true)
                arc.lineWidth = 2.5
                arc.stroke()
            }
            if paused {
                NSRect(x: center.x - 2.5, y: center.y - 2.5, width: 1.5, height: 5).fill()
                NSRect(x: center.x + 1, y: center.y - 2.5, width: 1.5, height: 5).fill()
            }
            return true
        }
        image.isTemplate = !working
        return image
    }
}
