/// Turns a noisy "is someone connected?" signal into clear connect and disconnect moments.
struct ConnectionTracker {
    static let pollsToConnect = 2
    static let pollsToDisconnect = 5

    enum Change { case none, connected, disconnected }

    private(set) var isConnected = false
    private var streak = 0

    mutating func update(connected: Bool) -> Change {
        guard connected != isConnected else {
            streak = 0
            return .none
        }
        streak += 1
        guard streak >= (isConnected ? Self.pollsToDisconnect : Self.pollsToConnect) else { return .none }
        streak = 0
        isConnected = connected
        return connected ? .connected : .disconnected
    }
}

/// Decides what to do with the virtual screen. Call `step` on every poll and carry out the command.
public struct Coordinator {
    public enum Command: Equatable {
        case none
        case show(ScreenSize)
        case hide
        /// Another display appeared, for example from High Performance mode. Leave the screens alone.
        case standAside
    }

    private var tracker = ConnectionTracker()
    private var knownDisplays: Set<UInt32>
    private var shown: ScreenSize?

    public init(displays: Set<UInt32>) { knownDisplays = displays }

    /// - Parameters:
    ///   - connected: whether Screen Sharing looks active right now
    ///   - displays: online displays, not counting our own
    ///   - size: the size the user has chosen
    public mutating func step(connected: Bool, displays: Set<UInt32>, size: ScreenSize) -> Command {
        let hasNewDisplay = !displays.isSubset(of: knownDisplays)
        switch tracker.update(connected: connected) {
        case .connected:
            return hasNewDisplay ? .standAside : show(size)
        case .disconnected:
            return hide()
        case .none:
            if !tracker.isConnected, !connected { knownDisplays = displays }
            guard let shown else { return .none }
            if hasNewDisplay {
                self.shown = nil
                return .standAside
            }
            return shown == size ? .none : show(size)
        }
    }

    private mutating func show(_ size: ScreenSize) -> Command {
        shown = size
        return .show(size)
    }

    private mutating func hide() -> Command {
        defer { shown = nil }
        return shown == nil ? .none : .hide
    }
}
