/// The size of the screen to create, in points ("looks like" size in System Settings).
public struct ScreenSize: Codable, Equatable, Sendable {
    public static let widths = 640...3840
    public static let heights = 400...2400
    public static let fallback = ScreenSize(width: 1440, height: 900)

    public var width: Int
    public var height: Int
    public var retina: Bool

    public init(width: Int, height: Int, retina: Bool = true) {
        self.width = width
        self.height = height
        self.retina = retina
    }

    public var isValid: Bool { Self.widths.contains(width) && Self.heights.contains(height) }
    public var pixelWidth: Int { width * (retina ? 2 : 1) }

    /// Accepts a MacBook name such as `macbook-pro-14`, or a size such as `1512x982`.
    public init?(_ text: String, retina: Bool = true) {
        let text = text.lowercased()
        if let model = MacBook.all.first(where: { $0.name == text }) {
            self.init(width: model.width, height: model.height, retina: retina)
            return
        }
        let parts = text.split(separator: "x", omittingEmptySubsequences: false)
        guard parts.count == 2, let width = Int(parts[0]), let height = Int(parts[1]) else { return nil }
        self.init(width: width, height: height, retina: retina)
        guard isValid else { return nil }
    }
}

extension ScreenSize: CustomStringConvertible {
    public var description: String { "\(width)x\(height)\(retina ? " Retina" : "")" }
}

/// Default "looks like" sizes of MacBook screens.
public struct MacBook: Equatable, Sendable {
    public let name: String
    public let label: String
    public let width: Int
    public let height: Int

    public static let all = [
        MacBook(name: "macbook-12", label: "MacBook 12-inch", width: 1280, height: 800),
        MacBook(name: "macbook-air-13", label: "MacBook Air 13-inch, up to M1", width: 1440, height: 900),
        MacBook(name: "macbook-air-13-m2", label: "MacBook Air 13-inch, M2 or later", width: 1470, height: 956),
        MacBook(name: "macbook-air-15", label: "MacBook Air 15-inch", width: 1710, height: 1107),
        MacBook(name: "macbook-pro-13", label: "MacBook Pro 13-inch", width: 1440, height: 900),
        MacBook(name: "macbook-pro-14", label: "MacBook Pro 14-inch", width: 1512, height: 982),
        MacBook(name: "macbook-pro-15-2015", label: "MacBook Pro 15-inch, 2012 to 2015", width: 1440, height: 900),
        MacBook(name: "macbook-pro-15", label: "MacBook Pro 15-inch, 2016 to 2019", width: 1680, height: 1050),
        MacBook(name: "macbook-pro-16-intel", label: "MacBook Pro 16-inch, Intel", width: 1792, height: 1120),
        MacBook(name: "macbook-pro-16", label: "MacBook Pro 16-inch, Apple silicon", width: 1728, height: 1117),
    ]
}
