// Renders scripts/search-icons/*.svg (24 x 24, this project's own drawings) into the core's folder bundle as
// <name>.png, <name>@2x.png and <name>@3x.png (24, 48 and 72 px, black on transparent; iOS tints them as templates).
// Run from the repository root on macOS: swift scripts/render-search-icons.swift
import AppKit

let source = URL(fileURLWithPath: "scripts/search-icons")
let output = URL(fileURLWithPath: "Resources/CYLSearchViewController.bundle")
let files = (try! FileManager.default.contentsOfDirectory(at: source, includingPropertiesForKeys: nil))
    .filter { $0.pathExtension == "svg" }.sorted { $0.path < $1.path }
for file in files {
    guard let image = NSImage(contentsOf: file) else { fatalError("cannot read \(file.path)") }
    for (scale, suffix) in [(1, ""), (2, "@2x"), (3, "@3x")] {
        let pixels = 24 * scale
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
                                      samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                      colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        image.draw(in: NSRect(x: 0, y: 0, width: pixels, height: pixels))
        NSGraphicsContext.restoreGraphicsState()
        var opaque = 0
        for x in 0..<pixels { for y in 0..<pixels where bitmap.colorAt(x: x, y: y)!.alphaComponent > 0.5 { opaque += 1 } }
        precondition(opaque > 0 && opaque < pixels * pixels * 3 / 4, "\(file.lastPathComponent): empty or filled")
        let name = file.deletingPathExtension().lastPathComponent + suffix + ".png"
        try! bitmap.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent(name))
        print("\(name): \(opaque) opaque pixels of \(pixels * pixels)")
    }
}
