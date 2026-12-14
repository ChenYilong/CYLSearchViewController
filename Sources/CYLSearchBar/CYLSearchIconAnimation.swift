//
//  CYLSearchIconAnimation.swift
//  CYLSearchViewController
//
//  The search icon of `CYLSearchBarView` driven by the progress of a page load: which animation engine plays it
//  (`CYLSearchIconEngines`) and, without an engine, the frames of the static magnifier (`CYLSearchIconFrames`).
//

import UIKit
#if canImport(CYLAnimatedItemViews)
import CYLAnimatedItemViews
#elseif canImport(CYLAnimatedItem)
import CYLAnimatedItem
#endif

/**
 * The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem. An engine is in the app
 * when the app adds its CYLAnimatedItem subspec (`CYLAnimatedItem/Lottie`, `/GIF`, `/Rive`, `/PAG`, `/SVGA`).
 */
@objc(CYLSearchIconEngines)
public final class CYLSearchIconEngines: NSObject {

    /**
     * The Lottie engine (a `.json` or `.lottie` file).
     */
    @objc public static let lottie = "Lottie"
    /**
     * The GIF engine.
     */
    @objc public static let gif = "GIF"
    /**
     * The Rive engine (`icons.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`).
     */
    @objc public static let rive = "Rive"
    /**
     * The PAG engine.
     */
    @objc public static let pag = "PAG"
    /**
     * The SVGA engine.
     */
    @objc public static let svga = "SVGA"

    /**
     * Every engine type, in the order the bar prefers one when the app names none and only one is in the build.
     */
    @objc public static let all = [lottie, gif, rive, pag, svga]

    /**
     * The engines the app loaded: those registered with the animator registry (what plays a file at run time), or whose
     * CYLAnimatedItem subspec is in the build. The build switch alone misses Rive, SVGA and GIF under Swift Package Manager.
     */
    @objc public static var available: [String] {
        let registered = Set(CYLTabBarItemAnimatorRegistry.animators().map { $0.identifier.lowercased() })
        return all.filter { registered.contains($0.lowercased()) || CYLAnimationTypeIsAvailable($0) }
    }

    /**
     * What the bar plays with: `preferred` when it is in the build; else the only engine besides GIF (GIF is built in
     * with ImageIO, not a loaded library, so it plays only when named); else nil (none, or several and none named).
     */
    static func resolve(preferred: String?, available: [String]) -> String? {
        if let preferred, !preferred.isEmpty {
            return available.first { $0.caseInsensitiveCompare(preferred) == .orderedSame }
        }
        let loaded = available.filter { $0.caseInsensitiveCompare(gif) != .orderedSame }
        return loaded.count == 1 ? loaded[0] : nil
    }
}

/**
 * The frames of the static magnifier, played when no engine plays the icon: the glass circles while a page loads, a loop in time.
 */
enum CYLSearchIconFrames {

    static let frameCount = 24
    /**
     * The seconds one loop takes.
     */
    static let loopDuration: TimeInterval = 1.2
    // The glyph is drawn at this share of the canvas, so that its circling stays inside the canvas and is not cut.
    private static let glyphScale: CGFloat = 0.8
    private static let orbitRadiusShare: CGFloat = 0.08
    private static var cache: [String: [UIImage]] = [:]

    /**
     * The index of the frame at `phase`, the share of the loop that has run (any value; its fraction counts).
     */
    static func index(forPhase phase: Double) -> Int {
        let fraction = phase - phase.rounded(.down)
        return min(frameCount - 1, Int(fraction * Double(frameCount)))
    }

    /**
     * The offset of the glyph from the centre at `phase`: one turn of a circle per loop.
     */
    static func offset(forPhase phase: Double, radius: CGFloat) -> CGPoint {
        let angle = CGFloat(phase - phase.rounded(.down)) * 2 * .pi
        return CGPoint(x: cos(angle) * radius, y: sin(angle) * radius)
    }

    /**
     * The template frame of `base` at `phase`, on a canvas as large as `base` so the icon keeps its size.
     */
    static func image(of base: UIImage, phase: Double) -> UIImage {
        let key = "\(base.hash)-\(base.size.width)x\(base.size.height)-\(base.scale)"
        if cache[key] == nil {
            let size = base.size
            let format = UIGraphicsImageRendererFormat()
            format.scale = base.scale
            format.opaque = false
            let renderer = UIGraphicsImageRenderer(size: size, format: format)
            let glyph = CGSize(width: size.width * glyphScale, height: size.height * glyphScale)
            let radius = min(size.width, size.height) * orbitRadiusShare
            cache[key] = (0..<frameCount).map { i in
                let offset = offset(forPhase: Double(i) / Double(frameCount), radius: radius)
                let origin = CGPoint(x: (size.width - glyph.width) / 2 + offset.x, y: (size.height - glyph.height) / 2 + offset.y)
                return renderer.image { _ in
                    base.withRenderingMode(.alwaysOriginal).draw(in: CGRect(origin: origin, size: glyph))
                }.withRenderingMode(.alwaysTemplate)
            }
        }
        return cache[key]![index(forPhase: phase)]
    }
}
