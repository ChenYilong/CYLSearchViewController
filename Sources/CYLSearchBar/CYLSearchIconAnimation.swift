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
     * The engines the app loaded: those whose CYLAnimatedItem subspec is in the build.
     */
    @objc public static var available: [String] {
        all.filter { CYLAnimationTypeIsAvailable($0) }
    }

    /**
     * What the bar plays with: `preferred` when it is in the build; else the only engine that is; else nil (no engine, or
     * several and none named: the app names one with `CYLSearchBarView.preferredSearchIconEngine`).
     */
    static func resolve(preferred: String?, available: [String]) -> String? {
        if let preferred, !preferred.isEmpty {
            return available.first { $0.caseInsensitiveCompare(preferred) == .orderedSame }
        }
        return available.count == 1 ? available[0] : nil
    }
}

/**
 * The frames of the static magnifier, played when no engine plays the icon: the glass circles once while a page loads and comes to
 * rest at the end, the motion of the Rive search icon.
 */
enum CYLSearchIconFrames {

    static let frameCount = 24
    private static var cache: [String: [UIImage]] = [:]

    /**
     * The index of the frame for `progress` (0 to 1): the first frame at 0, the last at 1, both the resting magnifier.
     */
    static func index(for progress: Float) -> Int {
        let clamped = progress.isNaN ? 0 : min(1, max(0, progress))
        return Int((clamped * Float(frameCount - 1)).rounded())
    }

    /**
     * The offset of the magnifier at `progress`: one loop of a circle whose radius rises and falls to nothing at both ends.
     */
    static func offset(for progress: Float, radius: CGFloat) -> CGPoint {
        let t = CGFloat(min(1, max(0, progress.isNaN ? 0 : progress)))
        let envelope = sin(.pi * t)
        let angle = 2 * .pi * t - .pi / 2
        return CGPoint(x: cos(angle) * radius * envelope, y: (sin(angle) + 1) * radius * envelope)
    }

    /**
     * The template frame of `base` for `progress`.
     */
    static func image(of base: UIImage, progress: Float) -> UIImage {
        let key = "\(base.hash)-\(base.size.width)x\(base.size.height)-\(base.scale)"
        if cache[key] == nil {
            let radius = max(1, base.size.width * 0.12)
            let size = base.size
            let renderer = UIGraphicsImageRenderer(size: size, format: { let f = UIGraphicsImageRendererFormat(); f.scale = base.scale; f.opaque = false; return f }())
            cache[key] = (0..<frameCount).map { i in
                let p = Float(i) / Float(frameCount - 1)
                let offset = offset(for: p, radius: radius)
                return renderer.image { _ in
                    base.withRenderingMode(.alwaysOriginal).draw(in: CGRect(origin: offset, size: size))
                }.withRenderingMode(.alwaysTemplate)
            }
        }
        return cache[key]![index(for: progress)]
    }
}
