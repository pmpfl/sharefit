import Testing

@testable import SharefitCore

@Suite struct CommandLineOptionsTests {
    private let pro14 = ScreenSize(width: 1512, height: 982)

    @Test func parsesCommands() throws {
        #expect(try CommandLineOptions.parse([]) == .help)
        #expect(try CommandLineOptions.parse(["--help"]) == .help)
        #expect(try CommandLineOptions.parse(["--version"]) == .version)
        #expect(try CommandLineOptions.parse(["run"]) == .run)
        #expect(try CommandLineOptions.parse(["status"]) == .status)
        #expect(try CommandLineOptions.parse(["list"]) == .list)
        #expect(try CommandLineOptions.parse(["use", "macbook-pro-14"]) == .use(pro14))
        #expect(try CommandLineOptions.parse(["setup"]) == .setup(nil))
        #expect(try CommandLineOptions.parse(["setup", "macbook-pro-14"]) == .setup(pro14))
        #expect(try CommandLineOptions.parse(["uninstall"]) == .uninstall)
        #expect(try CommandLineOptions.parse(["test"]) == .test(nil))
        #expect(try CommandLineOptions.parse(["test", "1512x982"]) == .test(pro14))
    }

    @Test func noRetinaWorksInAnyPosition() throws {
        let plain = ScreenSize(width: 1512, height: 982, retina: false)
        #expect(try CommandLineOptions.parse(["hold", "1512x982", "--no-retina"]) == .hold(plain))
        #expect(try CommandLineOptions.parse(["use", "--no-retina", "1512x982"]) == .use(plain))
    }

    @Test(arguments: [
        ["use"], ["hold"], ["use", "nope"], ["use", "1x1"], ["dance"], ["run", "now"], ["setup", "nope"],
        ["uninstall", "now"],
        ["use", "1440x900", "extra"], ["run", "--no-retina"], ["test", "--no-retina"],
    ])
    func rejectsBadInput(_ arguments: [String]) {
        #expect(throws: CommandLineOptions.Failure.self) { try CommandLineOptions.parse(arguments) }
    }
}
