import Foundation
import SharefitCore

func log(_ message: String) {
    let line = "\(ISO8601DateFormatter().string(from: Date())) \(message)\n"
    FileHandle.standardOutput.write(Data(line.utf8))
}

enum Settings {
    /// `SHAREFIT_CONFIG` exists for tests.
    static var url: URL {
        if let path = ProcessInfo.processInfo.environment["SHAREFIT_CONFIG"] { return URL(fileURLWithPath: path) }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/sharefit/config.json")
    }

    /// Falls back to a common size if the file is missing or broken, so a typo never stops the helper.
    static func load() -> ScreenSize {
        guard let data = try? Data(contentsOf: url),
            let size = try? JSONDecoder().decode(ScreenSize.self, from: data), size.isValid
        else { return .fallback }
        return size
    }

    static func save(_ size: ScreenSize) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try encoder.encode(size).write(to: url, options: .atomic)
    }
}

enum ScreenSharing {
    /// macOS starts ScreensharingAgent on demand when someone connects, and stops it afterwards.
    static func isActive() -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        process.arguments = ["-x", "ScreensharingAgent"]
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        guard (try? process.run()) != nil else { return false }
        process.waitUntilExit()
        return process.terminationStatus == 0
    }
}

/// Runs `sharefit hold` as a child process that owns the virtual screen. Ending it restores the displays.
/// The child also exits if this process dies, because its standard input closes.
@MainActor
final class ScreenHolder {
    private var child: (process: Process, lifeline: Pipe)?

    var isRunning: Bool { child?.process.isRunning ?? false }

    func show(_ size: ScreenSize) {
        hide()
        let process = Process()
        let lifeline = Pipe()
        process.executableURL = Bundle.main.executableURL
        process.arguments = ["hold", "\(size.width)x\(size.height)"] + (size.retina ? [] : ["--no-retina"])
        process.standardInput = lifeline
        do {
            try process.run()
            child = (process, lifeline)
        } catch {
            log("could not start the screen process: \(error.localizedDescription)")
        }
    }

    func hide() {
        guard let child else { return }
        try? child.lifeline.fileHandleForWriting.close()
        if child.process.isRunning { child.process.terminate() }
        child.process.waitUntilExit()
        self.child = nil
    }
}
