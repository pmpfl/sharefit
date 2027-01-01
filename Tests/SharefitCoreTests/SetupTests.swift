import Foundation
import Testing

@testable import SharefitCore

@Suite struct SetupTests {
    @Test func menuListsEveryModel() {
        for (index, model) in MacBook.all.enumerated() {
            #expect(Setup.menu.contains("\(index + 1)) \(model.label)"))
        }
    }

    @Test func understandsAnswers() {
        #expect(Setup.size(forAnswer: "1\n") == ScreenSize(MacBook.all[0].name))
        #expect(Setup.size(forAnswer: " \(MacBook.all.count) ") == ScreenSize(MacBook.all[MacBook.all.count - 1].name))
        #expect(Setup.size(forAnswer: "macbook-pro-14\n") == ScreenSize(width: 1512, height: 982))
        #expect(Setup.size(forAnswer: "1920x1200") == ScreenSize(width: 1920, height: 1200))
    }

    @Test(arguments: ["", "\n", "0", "-1", "99", "1.5", "yes"])
    func rejectsBadAnswers(_ answer: String) {
        #expect(Setup.size(forAnswer: answer) == nil)
    }

    @Test func launchAgentRunsTheBinary() throws {
        let data = try Setup.launchAgent(binary: "/Users/a & b/.sharefit/sharefit", log: "/tmp/<log>")
        let agent = try #require(try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        #expect(agent["Label"] as? String == Setup.label)
        #expect(agent["ProgramArguments"] as? [String] == ["/Users/a & b/.sharefit/sharefit", "run"])
        #expect(agent["StandardOutPath"] as? String == "/tmp/<log>")
        #expect(agent["KeepAlive"] as? Bool == true)
    }

    @Test func readsWhetherScreenSharingIsOn() {
        #expect(Setup.screenSharingEnabled(launchctl: "\t\"com.apple.screensharing\" => enabled") == true)
        #expect(Setup.screenSharingEnabled(launchctl: "\t\"com.apple.screensharing\" => disabled") == false)
        #expect(Setup.screenSharingEnabled(launchctl: "\t\"com.apple.screensharing\" => false") == true)
        #expect(Setup.screenSharingEnabled(launchctl: "\t\"com.apple.screensharing\" => true") == false)
        #expect(Setup.screenSharingEnabled(launchctl: "\t\"com.apple.screensharing\" => what") == nil)
        #expect(Setup.screenSharingEnabled(launchctl: "\t\"com.apple.ftpd\" => disabled") == nil)
    }
}
