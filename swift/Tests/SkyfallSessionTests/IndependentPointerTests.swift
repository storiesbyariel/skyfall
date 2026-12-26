import AppKit
import Testing
import SkyfallCore
@testable import SkyfallSession

@Suite struct IndependentPointerTests {
    @Test func spokenSites() {
        for speech in ["OpenX.com", "OpenX dot com.", "openx.com!"] {
            #expect(parseOpenURL(RealSession.spokenAddress(speech))?.url == "https://x.com")
        }
        for explicit in ["open openx.com", "type openx.com", "openai.com", "https://openx.com", "openx.com/path"] {
            #expect(RealSession.spokenAddress(explicit) == explicit)
        }
        #expect(parseOpenURL("openx.com")?.url == "https://openx.com")
    }

    @Test func pinnedMic() {
        #expect(MicSource.usesPinnedCapture(uid: "BuiltInMicrophoneDevice", cancelsEcho: false))
        #expect(!MicSource.usesPinnedCapture(uid: "BuiltInMicrophoneDevice", cancelsEcho: true))
        #expect(!MicSource.usesPinnedCapture(uid: nil, cancelsEcho: false))
        #expect(!MicSource.usesPinnedCapture(uid: "headset", cancelsEcho: false))
    }

    @Test("AX presses leave the pointer alone, motion is allowed, explicit input pauses",
          arguments: [CGEventType.leftMouseDown, .keyDown, .scrollWheel])
    func independentPress(_ input: CGEventType) async throws {
        let tree = SkyfallCore.repoRoot().appendingPathComponent("tests/fixtures/skyfall_fixture_tree.txt")
        let h = LiveHarness(tree: tree, elements: try parseTreeFile(tree), appName: "Skyfall Fixture")
        h.driver.independentPointerEnabled = { true }
        h.enableLive()
        h.autoAck = false
        h.driver.settleTimeoutMs = 1500
        let presses = CounterBox()
        h.driver.elementPresser = { _ in presses.increment(); return true }
        h.driver.submitRequest("Search")
        try await h.collector.waitUntil { _ in presses.current == 1 }
        #expect(h.poster.events.isEmpty)
        h.tap.firePhysical(type: .mouseMoved, location: CGPoint(x: 10, y: 10))
        h.tap.firePhysical(type: .mouseMoved, location: CGPoint(x: 600, y: 400))
        try await Task.sleep(for: .milliseconds(60))
        #expect(!h.session.snapshot.paused)
        h.tap.firePhysical(type: input)
        try await h.collector.waitUntil { events in
            events.contains { if case .livePaused = $0 { return true }; return false }
        }
        #expect(h.session.snapshot.paused)
    }

    @Test func physicalFallbackStopsOnMotion() async throws {
        let tree = SkyfallCore.repoRoot().appendingPathComponent("tests/fixtures/skyfall_fixture_tree.txt")
        let h = LiveHarness(tree: tree, elements: try parseTreeFile(tree), appName: "Skyfall Fixture")
        h.enableLive()
        h.driver.independentPointerEnabled = { true }
        h.driver.mouseHomeProvider = { CGPoint(x: 15, y: 20) }
        h.poster.onMove = { [weak h] in h?.tap.firePhysical(type: .mouseMoved) }
        h.driver.submitRequest("Search")
        try await h.collector.waitUntil { events in
            events.contains { if case .livePaused = $0 { return true }; return false }
        }
        #expect(!h.poster.events.contains { $0.hasPrefix("mouseDown") || $0 == "move 15,20" })
    }
}
