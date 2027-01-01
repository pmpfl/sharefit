import AppKit
import SharefitCore

let version = "0.2.0"

func fail(_ message: String, code: Int32 = 1) -> Never {
    FileHandle.standardError.write(Data("sharefit: \(message)\n".utf8))
    exit(code)
}

@MainActor
func pause(_ seconds: Double) { RunLoop.main.run(until: Date().addingTimeInterval(seconds)) }

@MainActor
func hold(_ size: ScreenSize) {
    FileHandle.standardInput.readabilityHandler = { if $0.availableData.isEmpty { exit(0) } }
    do {
        let screen = try FittedScreen(size)
        log("screen on: \(Displays.summary())")
        withExtendedLifetime(screen) { RunLoop.main.run() }
    } catch let failure as FittedScreen.Failure {
        log("screen failed: \(failure.message)")
        exit(1)
    } catch {
        log("screen failed: \(error.localizedDescription)")
        exit(1)
    }
}

@MainActor
func test(_ size: ScreenSize) {
    alarm(30)  // Never leave someone stuck with a test screen.
    log("before: \(Displays.summary())")
    let holder = ScreenHolder()
    holder.show(size)
    pause(5)
    let worked = holder.isRunning
    holder.hide()
    pause(2)
    log("after: \(Displays.summary())")
    let restored = Set(Displays.online()) == Displays.others()
    if !worked || !restored { fail("the test failed, see the lines above") }
    log("test passed")
}

@MainActor
final class ConnectionWatcher {
    private var coordinator = Coordinator(displays: Displays.others())
    private let holder = ScreenHolder()

    func run() {
        log("sharefit \(version) started, size \(Settings.load())")
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in MainActor.assumeIsolated { self.poll() } }
        RunLoop.main.run()
    }

    private func poll() {
        let command = coordinator.step(
            connected: ScreenSharing.isActive(), displays: Displays.others(), size: Settings.load())
        switch command {
        case .none: break
        case .show(let size):
            log("connected, showing \(size)")
            holder.show(size)
        case .hide:
            holder.hide()
            log("disconnected, displays restored")
        case .standAside:
            holder.hide()
            log("another display appeared, leaving the screens alone until the next connection")
        }
    }
}

do {
    let options = try CommandLineOptions.parse(Array(CommandLine.arguments.dropFirst()))
    switch options {
    case .help: print(CommandLineOptions.usage)
    case .version: print(version)
    case .list:
        for model in MacBook.all {
            let name = model.name.padding(toLength: 22, withPad: " ", startingAt: 0)
            print("\(name)\(model.width)x\(model.height)  \(model.label)")
        }
    case .setup(let size):
        do { try Installer.setUp(size) } catch { fail("setup failed: \(error.localizedDescription)") }
    case .uninstall: Installer.uninstall()
    case .use(let size):
        do { try Settings.save(size) } catch { fail("could not save: \(error.localizedDescription)") }
        print("Screen size is now \(size).")
    case .status:
        print("Screen Sharing: \(ScreenSharing.isActive() ? "connected" : "not connected")")
        print("Size:           \(Settings.load())")
        print("Displays:       \(Displays.summary())")
    case .run, .hold, .test:
        _ = NSApplication.shared  // Connects to the window server.
        if case .hold(let size) = options { hold(size) }
        if case .test(let size) = options { test(size ?? Settings.load()) }
        if case .run = options { ConnectionWatcher().run() }
    }
} catch let failure as CommandLineOptions.Failure {
    fail(failure.message, code: 2)
}
