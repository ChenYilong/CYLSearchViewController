import AppKit
import ImageIO
import UniformTypeIdentifiers
// 24 frames, 96x96, transparent: a magnifier whose glass circles (radius 8% of the size), dark gray strokes.
let n = 24
let size = 96
let out = CommandLine.arguments[1]
guard let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.gif.identifier as CFString, n, nil) else { exit(1) }
CGImageDestinationSetProperties(dest, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
for i in 0..<n {
    let a = Double(i) / Double(n) * 2 * .pi
    let dx = cos(a) * 7.6
    let dy = sin(a) * 7.6
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setStrokeColor(CGColor(red: 0.2, green: 0.2, blue: 0.22, alpha: 1))
    ctx.setLineWidth(7); ctx.setLineCap(.round)
    let c = CGPoint(x: 42 + dx, y: 54 + dy)
    ctx.strokeEllipse(in: CGRect(x: c.x - 19, y: c.y - 19, width: 38, height: 38))
    ctx.move(to: CGPoint(x: c.x + 13.4, y: c.y - 13.4)); ctx.addLine(to: CGPoint(x: c.x + 30, y: c.y - 30)); ctx.strokePath()
    CGImageDestinationAddImage(dest, ctx.makeImage()!, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 0.05]] as CFDictionary)
}
exit(CGImageDestinationFinalize(dest) ? 0 : 2)
