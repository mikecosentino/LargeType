// Draws the app icon: swift make-icon.swift <out.iconset>
import AppKit
let out = CommandLine.arguments[1]
try FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
for (pt, scale) in [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2), (256, 1), (256, 2), (512, 1), (512, 2)] {
    let px = pt * scale, s = CGFloat(px)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let tile = NSRect(x: s * 0.1, y: s * 0.1, width: s * 0.8, height: s * 0.8)
    let shape = NSBezierPath(roundedRect: tile, xRadius: s * 0.18, yRadius: s * 0.18)
    NSColor.white.setFill(); shape.fill()
    NSColor(white: 0, alpha: 0.12).setStroke(); shape.lineWidth = max(1, s * 0.004); shape.stroke()
    let text = NSMutableAttributedString()
    for (c, color) in [("A", NSColor(red: 0.64, green: 0.47, blue: 0.33, alpha: 1)), ("a", NSColor(white: 0.15, alpha: 1)),
                       ("1", NSColor(red: 1, green: 0.55, blue: 0.16, alpha: 1))] {
        text.append(NSAttributedString(string: c, attributes: [.font: NSFont.monospacedSystemFont(ofSize: s * 0.36, weight: .semibold), .foregroundColor: color]))
    }
    let size = text.size()
    text.draw(at: NSPoint(x: (s - size.width) / 2, y: (s - size.height) / 2))
    NSGraphicsContext.current?.flushGraphics()
    try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/icon_\(pt)x\(pt)\(scale == 2 ? "@2x" : "").png"))
}
