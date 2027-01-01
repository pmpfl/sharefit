import Testing

@testable import SharefitCore

private let size = ScreenSize(width: 1440, height: 900)
private let monitor: UInt32 = 1
private let newDisplay: UInt32 = 9

/// Runs several polls and returns the commands that are not `.none`.
private func poll(
    _ coordinator: inout Coordinator, _ connected: Bool, times: Int = 1,
    displays: Set<UInt32> = [monitor], size: ScreenSize = size
) -> [Coordinator.Command] {
    (0..<times).map { _ in coordinator.step(connected: connected, displays: displays, size: size) }
        .filter { $0 != .none }
}

private func connectedCoordinator() -> Coordinator {
    var coordinator = Coordinator(displays: [monitor])
    #expect(poll(&coordinator, true, times: 2) == [.show(size)])
    return coordinator
}

@Suite struct CoordinatorTests {
    @Test func idleDoesNothing() {
        var coordinator = Coordinator(displays: [monitor])
        #expect(poll(&coordinator, false, times: 20).isEmpty)
    }

    @Test func showsOnceWhenConnected() {
        var coordinator = Coordinator(displays: [monitor])
        #expect(poll(&coordinator, true).isEmpty)
        #expect(poll(&coordinator, true) == [.show(size)])
        #expect(poll(&coordinator, true, times: 20).isEmpty)
    }

    @Test func ignoresASinglePoll() {
        var coordinator = Coordinator(displays: [monitor])
        for _ in 0..<5 {
            #expect(poll(&coordinator, true).isEmpty)
            #expect(poll(&coordinator, false).isEmpty)
        }
    }

    @Test func ignoresAShortDrop() {
        var coordinator = connectedCoordinator()
        #expect(poll(&coordinator, false, times: ConnectionTracker.pollsToDisconnect - 1).isEmpty)
        #expect(poll(&coordinator, true).isEmpty)
        #expect(poll(&coordinator, false, times: ConnectionTracker.pollsToDisconnect - 1).isEmpty)
    }

    @Test func hidesAfterDisconnectAndCanReconnect() {
        var coordinator = connectedCoordinator()
        #expect(poll(&coordinator, false, times: 20) == [.hide])
        #expect(poll(&coordinator, true, times: 2) == [.show(size)])
    }

    @Test func appliesANewSizeWhileConnected() {
        var coordinator = connectedCoordinator()
        let other = ScreenSize(width: 1512, height: 982)
        #expect(poll(&coordinator, true, times: 3, size: other) == [.show(other)])
    }

    @Test func standsAsideWhenTheConnectionBringsItsOwnDisplay() {
        var coordinator = Coordinator(displays: [monitor])
        #expect(poll(&coordinator, true, times: 5, displays: [monitor, newDisplay]) == [.standAside])
        #expect(poll(&coordinator, false, times: 10).isEmpty)
    }

    @Test func standsAsideOnceWhenADisplayAppearsLater() {
        var coordinator = connectedCoordinator()
        #expect(poll(&coordinator, true, times: 5, displays: [monitor, newDisplay]) == [.standAside])
        #expect(poll(&coordinator, true, times: 5).isEmpty)
        #expect(poll(&coordinator, false, times: 10).isEmpty)
        #expect(poll(&coordinator, true, times: 2) == [.show(size)])
    }

    @Test func learnsAboutNewMonitorsWhileIdle() {
        var coordinator = Coordinator(displays: [monitor])
        #expect(poll(&coordinator, false, displays: [monitor, newDisplay]).isEmpty)
        #expect(poll(&coordinator, true, times: 2, displays: [monitor, newDisplay]) == [.show(size)])
    }

    @Test func keepsGoingWhenAMonitorIsUnplugged() {
        var coordinator = connectedCoordinator()
        #expect(poll(&coordinator, true, times: 5, displays: []).isEmpty)
    }
}
