import Foundation

/// Questions and files for `sharefit setup`.
public enum Setup {
    public static let label = "io.github.pmpfl.sharefit"

    /// The numbered list shown to people who did not name their MacBook.
    public static var menu: String {
        let lines = MacBook.all.enumerated().map { index, model in
            let number = String(repeating: " ", count: index < 9 ? 1 : 0) + "\(index + 1)"
            return "  \(number)) \(model.label)"
        }
        return (["Which MacBook do you connect from?", ""] + lines).joined(separator: "\n")
    }

    /// Accepts a number from the menu, a MacBook name, or a size.
    public static func size(forAnswer answer: String) -> ScreenSize? {
        let answer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        if let number = Int(answer) {
            guard MacBook.all.indices.contains(number - 1) else { return nil }
            return ScreenSize(MacBook.all[number - 1].name)
        }
        return ScreenSize(answer)
    }

    /// The login agent that keeps `sharefit run` going.
    public static func launchAgent(binary: String, log: String) throws -> Data {
        let agent: [String: Any] = [
            "Label": label,
            "ProgramArguments": [binary, "run"],
            "RunAtLoad": true,
            "KeepAlive": true,
            "ThrottleInterval": 10,
            "LimitLoadToSessionType": "Aqua",
            "StandardOutPath": log,
            "StandardErrorPath": log,
        ]
        return try PropertyListSerialization.data(fromPropertyList: agent, format: .xml, options: 0)
    }

    /// Reads the output of `launchctl print-disabled system`. Nil means we can't tell.
    public static func screenSharingEnabled(launchctl output: String) -> Bool? {
        guard let line = output.split(separator: "\n").first(where: { $0.contains("\"com.apple.screensharing\"") })
        else { return nil }
        if line.hasSuffix("enabled") || line.hasSuffix("false") { return true }
        if line.hasSuffix("disabled") || line.hasSuffix("true") { return false }
        return nil
    }
}
