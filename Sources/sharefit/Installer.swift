import Foundation
import SharefitCore

/// Installs sharefit for the current user. No admin rights needed.
enum Installer {
    private static let home = FileManager.default.homeDirectoryForCurrentUser
    private static let folder = home.appendingPathComponent(".sharefit")
    private static let binary = folder.appendingPathComponent("sharefit")
    private static let agent = home.appendingPathComponent("Library/LaunchAgents/\(Setup.label).plist")
    private static let logFile = home.appendingPathComponent("Library/Logs/sharefit.log")
    private static var service: String { "gui/\(getuid())/\(Setup.label)" }

    static func setUp(_ requested: ScreenSize?) throws {
        guard getuid() != 0 else { fail("please run this without sudo") }
        guard let size = requested ?? ask() else {
            fail("tell me which MacBook you connect from, for example: sharefit setup macbook-pro-14", code: 2)
        }
        stop()
        try Settings.save(size)
        try copyBinary()
        try write(Setup.launchAgent(binary: binary.path, log: logFile.path), to: agent)
        guard launchctl(["bootstrap", "gui/\(getuid())", agent.path]).status == 0 else {
            fail("macOS did not start sharefit. Log out, log in again, and run: ~/.sharefit/sharefit status")
        }
        print("\nDone. sharefit is running, and starts by itself when you log in.")
        print("Screen size: \(size)")
        if Setup.screenSharingEnabled(launchctl: launchctl(["print-disabled", "system"]).output) == false {
            print("\nScreen Sharing is off on this Mac. Turn it on in System Settings > General > Sharing.")
        }
        print("\nNow connect from your MacBook with Screen Sharing. The screen changes after a few seconds.")
        print("Change the size:  ~/.sharefit/sharefit setup")
        print("Remove sharefit:  ~/.sharefit/sharefit uninstall")
    }

    static func uninstall() {
        stop()
        for file in [agent, logFile, binary, Settings.url] { try? FileManager.default.removeItem(at: file) }
        rmdir(folder.path)  // Only removes it if it is empty.
        print("sharefit is removed. Your displays are back to normal.")
    }

    /// Asks on the terminal itself, because standard input is the script in `curl ... | bash`.
    private static func ask() -> ScreenSize? {
        guard let terminal = fopen("/dev/tty", "r") else { return nil }
        defer { fclose(terminal) }
        print(Setup.menu)
        for _ in 0..<5 {
            print("\nType a number, or a size such as 1512x982: ", terminator: "")
            fflush(stdout)
            var buffer = [CChar](repeating: 0, count: 100)
            guard fgets(&buffer, Int32(buffer.count), terminal) != nil else { return nil }
            let answer = String(decoding: buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
            if let size = Setup.size(forAnswer: answer) { return size }
            print("That is not in the list.")
        }
        return nil
    }

    private static func copyBinary() throws {
        guard let source = Bundle.main.executableURL?.resolvingSymlinksInPath(),
            source != binary.resolvingSymlinksInPath()
        else { return }
        try write(Data(contentsOf: source), to: binary)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: binary.path)
    }

    private static func write(_ data: Data, to url: URL) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }

    private static func stop() {
        launchctl(["bootout", service])
        for _ in 0..<25 where launchctl(["print", service]).status == 0 { usleep(200_000) }
    }

    @discardableResult
    private static func launchctl(_ arguments: [String]) -> (status: Int32, output: String) {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        process.arguments = arguments
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        guard (try? process.run()) != nil else { return (-1, "") }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, String(decoding: data, as: UTF8.self))
    }
}
