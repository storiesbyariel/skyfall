import AppKit
import IOKit.hid

/// USB HID keyboard page, F5. Do not subscribe to other key values.
struct F5State {
    private(set) var held = false

    mutating func change(page: UInt32, usage: UInt32, value: Int) -> Bool? {
        guard page == 7, usage == 0x3e, value == 0 || value == 1 else { return nil }
        let down = value == 1
        guard down != held else { return nil }
        held = down
        return down
    }
}

/// Nonexclusive: do not take over the keyboard or synthesize Option-Space.
/// The app delegate owns this object for the app's lifetime. All callbacks
/// run on the main run loop, including during menu tracking.
@MainActor
final class F5Monitor: NSObject {
    private var manager: IOHIDManager?
    private var state = F5State()
    private var enabled = false
    var onChange: ((Bool) -> Void)?

    func setEnabled(_ enabled: Bool) {
        guard self.enabled != enabled else { return }
        self.enabled = enabled
        if !enabled {
            if let manager {
                IOHIDManagerUnscheduleFromRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue)
                IOHIDManagerClose(manager, 0)
                self.manager = nil
            }
            NSWorkspace.shared.notificationCenter.removeObserver(self)
            releaseKey()
            return
        }
        guard manager == nil else { return }
        for name in [NSWorkspace.willSleepNotification, NSWorkspace.sessionDidResignActiveNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(releaseKey), name: name, object: nil
            )
        }
        let hid = IOHIDManagerCreate(kCFAllocatorDefault, 0)
        IOHIDManagerSetDeviceMatching(hid, [
            kIOHIDDeviceUsagePageKey: 1, kIOHIDDeviceUsageKey: 6, kIOHIDBuiltInKey: true
        ] as [String: Any] as CFDictionary)
        IOHIDManagerSetInputValueMatching(hid, [
            kIOHIDElementUsagePageKey: 7, kIOHIDElementUsageKey: 0x3e
        ] as CFDictionary)
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterInputValueCallback(hid, { context, result, _, input in
            guard let context, result == kIOReturnSuccess else { return }
            let element = IOHIDValueGetElement(input)
            let page = IOHIDElementGetUsagePage(element)
            let usage = IOHIDElementGetUsage(element)
            let value = IOHIDValueGetIntegerValue(input)
            let observer = Unmanaged<F5Monitor>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated {
                observer.receive(page: page, usage: usage, value: value)
            }
        }, context)
        IOHIDManagerRegisterDeviceRemovalCallback(hid, { context, _, _, _ in
            guard let context else { return }
            let observer = Unmanaged<F5Monitor>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { observer.releaseKey() }
        }, context)
        guard IOHIDManagerOpen(hid, 0) == kIOReturnSuccess else {
            IOHIDManagerClose(hid, 0)
            NSLog("Skyfall: built-in F5 unavailable. Check Input Monitoring or use Fn-F5.")
            return
        }
        manager = hid
        IOHIDManagerScheduleWithRunLoop(hid, CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue)
    }

    // If macOS denies raw keyboard access, standard F5 (usually Fn-F5)
    // can still arrive through the existing AppKit event monitors.
    func handleStandardKey(_ event: NSEvent) {
        guard enabled, manager == nil, event.type == .keyDown || event.type == .keyUp,
              event.keyCode == 96, !event.isARepeat else { return }
        receive(page: 7, usage: 0x3e, value: event.type == .keyDown ? 1 : 0)
    }

    private func receive(page: UInt32, usage: UInt32, value: Int) {
        guard enabled else { return }
        if value == 1 && !NSEvent.modifierFlags.intersection([.command, .control, .option, .shift]).isEmpty {
            return
        }
        if let down = state.change(page: page, usage: usage, value: value) {
            onChange?(down)
        }
    }

    @objc private func releaseKey() {
        guard state.held else { return }
        state = F5State()
        onChange?(false)
    }
}
