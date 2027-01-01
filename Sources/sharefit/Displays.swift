import CoreGraphics
import Foundation
import SharefitCore
import VirtualDisplay

enum Displays {
    /// Marks the displays we create ("SF").
    static let ourVendor: UInt32 = 0x5346

    static func online() -> [CGDirectDisplayID] {
        var ids = [CGDirectDisplayID](repeating: 0, count: 32)
        var count: UInt32 = 0
        guard CGGetOnlineDisplayList(UInt32(ids.count), &ids, &count) == .success else { return [] }
        return Array(ids.prefix(Int(count)))
    }

    static func others() -> Set<CGDirectDisplayID> {
        Set(online().filter { CGDisplayVendorNumber($0) != ourVendor })
    }

    static func summary() -> String {
        online().map { id in
            let bounds = CGDisplayBounds(id)
            let mode = CGDisplayCopyDisplayMode(id)
            var text = "\(Int(bounds.width))x\(Int(bounds.height))"
            if let mode, mode.pixelWidth > mode.width { text += " Retina" }
            if CGDisplayVendorNumber(id) == ourVendor { text += " (sharefit)" }
            if CGDisplayMirrorsDisplay(id) != kCGNullDirectDisplay { text += " (mirroring)" }
            return text
        }.joined(separator: ", ")
    }
}

/// Creates the virtual screen and makes every other display mirror it.
/// macOS undoes all of this when the process ends. Releasing the object alone is not reliable.
@MainActor
final class FittedScreen {
    struct Failure: Error { let message: String }

    private let display: SFVirtualDisplay

    init(_ size: ScreenSize) throws {
        guard SFVirtualDisplay.isSupported else {
            throw Failure(message: "this macOS version does not support virtual displays")
        }
        let others = Displays.online()
        guard
            let display = SFVirtualDisplay(
                name: "sharefit", width: UInt32(size.width), height: UInt32(size.height),
                retina: size.retina, vendor: Displays.ourVendor)
        else { throw Failure(message: "macOS refused to create a \(size) display") }
        self.display = display
        let id = display.displayID

        try Self.wait("the display did not start") { CGDisplayIsActive(id) != 0 }
        // The list of modes stays empty until the new display has been configured once.
        try Self.configure { config in
            CGConfigureDisplayOrigin(config, id, 0, 0)
            var x = Int32(size.width)
            for other in others {
                CGConfigureDisplayOrigin(config, other, x, 0)
                x += Int32(CGDisplayBounds(other).width)
            }
        }
        try Self.wait("the display has no \(size) mode") { Self.mode(for: size, on: id) != nil }
        let mode = Self.mode(for: size, on: id)
        // Mirroring leaves one desktop, so the viewer sees only this screen.
        try Self.configure { config in
            CGConfigureDisplayWithDisplayMode(config, id, mode, nil)
            for other in others { CGConfigureDisplayMirrorOfDisplay(config, other, id) }
        }
    }

    private static func mode(for size: ScreenSize, on id: CGDirectDisplayID) -> CGDisplayMode? {
        let options = [kCGDisplayShowDuplicateLowResolutionModes: true] as CFDictionary
        let modes = CGDisplayCopyAllDisplayModes(id, options) as? [CGDisplayMode] ?? []
        return modes.first {
            $0.width == size.width && $0.height == size.height && $0.pixelWidth == size.pixelWidth
        }
    }

    private static func wait(_ problem: String, until ready: () -> Bool) throws {
        for _ in 0..<50 {
            if ready() { return }
            RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        }
        throw Failure(message: problem)
    }

    private static func configure(_ changes: (CGDisplayConfigRef?) -> Void) throws {
        var config: CGDisplayConfigRef?
        guard CGBeginDisplayConfiguration(&config) == .success else {
            throw Failure(message: "could not start changing the displays")
        }
        changes(config)
        let result = CGCompleteDisplayConfiguration(config, .forAppOnly)
        guard result == .success else {
            throw Failure(message: "could not change the displays (error \(result.rawValue))")
        }
    }
}
