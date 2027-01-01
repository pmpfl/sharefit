public enum CommandLineOptions: Equatable, Sendable {
    case setup(ScreenSize?)
    case uninstall
    case run
    case status
    case list
    case use(ScreenSize)
    case test(ScreenSize?)
    /// Internal: owns the virtual screen until standard input closes.
    case hold(ScreenSize)
    case version
    case help

    public struct Failure: Error, Equatable {
        public let message: String
    }

    public static let usage = """
        sharefit: fits your Mac's screen to your MacBook during Screen Sharing

        usage:
          sharefit setup [<name or size>]   install, or change the MacBook
          sharefit uninstall                remove sharefit
          sharefit list                     show the MacBook names you can use
          sharefit use <name or size>       choose the size, e.g. macbook-pro-14 or 1512x982
          sharefit test [<name or size>]    show the screen for 5 seconds
          sharefit status                   show the connection, size and displays
          sharefit run                      wait for connections (the login agent does this)

        Add --no-retina to setup, use or test for a less sharp but faster screen.
        """

    public static func parse(_ arguments: [String]) throws -> CommandLineOptions {
        let retina = !arguments.contains("--no-retina")
        let words = arguments.filter { $0 != "--no-retina" }
        guard let command = words.first else { return .help }

        func size() throws -> ScreenSize? {
            guard words.count > 1 else {
                if retina { return nil }
                throw Failure(message: "--no-retina needs a MacBook name or size")
            }
            guard let size = ScreenSize(words[1], retina: retina) else {
                throw Failure(message: "'\(words[1])' is not a known MacBook or a valid size. Try: sharefit list")
            }
            return size
        }
        func requiredSize() throws -> ScreenSize {
            guard let size = try size() else { throw Failure(message: "\(command) needs a MacBook name or size") }
            return size
        }

        let takesSize = ["setup", "use", "test", "hold"].contains(command)
        guard words.count <= (takesSize ? 2 : 1) else { throw Failure(message: "too many arguments") }
        guard takesSize || retina else { throw Failure(message: "--no-retina does not work with \(command)") }

        switch command {
        case "setup": return .setup(try size())
        case "uninstall": return .uninstall
        case "run": return .run
        case "status": return .status
        case "list": return .list
        case "use": return .use(try requiredSize())
        case "test": return .test(try size())
        case "hold": return .hold(try requiredSize())
        case "version", "--version": return .version
        case "help", "--help", "-h": return .help
        default: throw Failure(message: "unknown command '\(command)'")
        }
    }
}
