import Foundation
import Testing

@testable import SharefitCore

@Suite struct ScreenSizeTests {
    @Test func parsesModelsAndSizes() {
        #expect(ScreenSize("macbook-pro-14") == ScreenSize(width: 1512, height: 982))
        #expect(ScreenSize("MacBook-Pro-14") == ScreenSize(width: 1512, height: 982))
        #expect(ScreenSize("1440x900", retina: false) == ScreenSize(width: 1440, height: 900, retina: false))
    }

    @Test(arguments: [
        "", "x", "1440", "1440x", "x900", "1440x900x2", "-1440x900", "0x0", "639x900", "1440x399", "3841x900",
        "1440x2401", "99999999999999999999x900", "1440 x 900", "macbook",
    ])
    func rejectsBadText(_ text: String) {
        #expect(ScreenSize(text) == nil)
    }

    @Test func acceptsTheLimits() {
        #expect(ScreenSize("640x400") != nil)
        #expect(ScreenSize("3840x2400") != nil)
    }

    @Test func retinaDoublesThePixels() {
        #expect(ScreenSize(width: 1440, height: 900).pixelWidth == 2880)
        #expect(ScreenSize(width: 1440, height: 900, retina: false).pixelWidth == 1440)
    }

    @Test func describesItself() {
        #expect("\(ScreenSize(width: 1440, height: 900))" == "1440x900 Retina")
        #expect("\(ScreenSize(width: 1440, height: 900, retina: false))" == "1440x900")
    }

    @Test func survivesSavingAndLoading() throws {
        let size = ScreenSize(width: 1728, height: 1117, retina: false)
        #expect(try JSONDecoder().decode(ScreenSize.self, from: JSONEncoder().encode(size)) == size)
    }

    @Test func everyModelIsValidAndUnique() {
        for model in MacBook.all { #expect(ScreenSize(model.name)?.isValid == true, "\(model.name)") }
        #expect(Set(MacBook.all.map(\.name)).count == MacBook.all.count)
        #expect(ScreenSize.fallback.isValid)
    }
}
