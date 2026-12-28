// Draws the app icon: a timer face with 25 minutes marked.
// Usage: swift Scripts/icon.swift <output.iconset>
import AppKit

func color(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}

/// Drawn on a 1024 grid, origin at the bottom left.
func draw() {
    // Apple's icon grid: an 824 square with a 185 corner, centered.
    let red = color(0xC5301D)
    red.setFill()
    NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185).fill()

    NSColor.white.setFill()
    disc(radius: 290).fill()

    // 25 of 60 minutes is 150 degrees, clockwise from 12 o'clock.
    let wedge = NSBezierPath()
    wedge.move(to: center)
    wedge.appendArc(withCenter: center, radius: 250, startAngle: 90, endAngle: -60, clockwise: true)
    wedge.close()
    red.setFill()
    wedge.fill()

    color(0x232327).setFill()
    disc(radius: 34).fill()
}

let center = NSPoint(x: 512, y: 512)

func disc(radius: CGFloat) -> NSBezierPath {
    NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
}

func png(_ pixels: Int) throws -> Data {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
        let context = NSGraphicsContext(bitmapImageRep: rep) else { throw CocoaError(.fileWriteUnknown) }
    NSGraphicsContext.current = context
    context.cgContext.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
    draw()
    context.flushGraphics()
    guard let data = rep.representation(using: .png, properties: [:]) else { throw CocoaError(.fileWriteUnknown) }
    return data
}

guard CommandLine.arguments.count == 2 else { fatalError("usage: icon.swift <output.iconset>") }
let folder = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    try png(size).write(to: folder.appendingPathComponent("icon_\(size)x\(size).png"))
    try png(size * 2).write(to: folder.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
