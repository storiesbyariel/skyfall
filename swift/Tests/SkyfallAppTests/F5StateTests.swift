import Testing
@testable import SkyfallApp

@Suite struct F5StateTests {
    @Test func holdAndRelease() {
        var state = F5State()
        #expect(state.change(page: 7, usage: 0x3e, value: 0) == nil)
        #expect(state.change(page: 7, usage: 0x3e, value: 1) == true)
        #expect(state.change(page: 7, usage: 0x3e, value: 1) == nil)
        #expect(state.change(page: 7, usage: 0x3e, value: 2) == nil)
        #expect(state.held)
        #expect(state.change(page: 7, usage: 0x3e, value: 0) == false)
        #expect(state.change(page: 7, usage: 0x3e, value: 0) == nil)
        #expect(!state.held)
        #expect(state.change(page: 7, usage: 0x3e, value: 1) == true)
    }

    @Test func ignoresUnrelatedKeys() {
        var state = F5State()
        for usage: UInt32 in [0xe2, 0x2c, 0x3d, 0x3f] { // Option, Space, F4, F6
            #expect(state.change(page: 7, usage: usage, value: 1) == nil)
        }
        #expect(state.change(page: 12, usage: 0x3e, value: 1) == nil)
        #expect(!state.held)
        #expect(state.change(page: 7, usage: 0x3e, value: 1) == true)
        #expect(state.change(page: 7, usage: 0x2c, value: 0) == nil)
        #expect(state.held)
    }
}
