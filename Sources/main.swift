import AppKit
import ApplicationServices

var eventTap: CFMachPort?

let handleEvent: CGEventTapCallBack = { _, type, event, _ in
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        // macOS switches off slow taps; without this, reversal would silently stop.
        if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
    } else if type == .scrollWheel && isWheelEvent(event) {
        reverseScroll(event)
    }
    return Unmanaged.passUnretained(event)
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "Mouse Scroll Reverser")
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quit Mouse Scroll Reverser", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        item.menu = menu
        statusItem = item

        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        if AXIsProcessTrustedWithOptions(options) {
            startTap()
        } else {
            // Start as soon as access is granted, without needing a relaunch.
            Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
                guard AXIsProcessTrusted() else { return }
                timer.invalidate()
                self?.startTap()
            }
        }
    }

    private func startTap() {
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .tailAppendEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(1) << CGEventType.scrollWheel.rawValue,
            callback: handleEvent,
            userInfo: nil
        ) else {
            let alert = NSAlert()
            alert.messageText = "Could not read scroll events"
            alert.informativeText = "In System Settings > Privacy & Security > Accessibility, remove Mouse Scroll Reverser, add it again, then reopen the app."
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
            NSApp.terminate(nil)
            return
        }
        eventTap = tap
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
