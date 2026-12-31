import AppKit
import ServiceManagement
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private let menu = NSMenu()
    private let panel = PanelController()
    private let settings = SettingsController()
    private var hotKey: HotKey!
    private var isReading = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "textformat.size", accessibilityDescription: "LargeType")
        statusItem.button?.toolTip = "Click to show large type. Option-click for the menu."
        statusItem.button?.target = self
        statusItem.button?.action = #selector(statusItemClicked)
        statusItem.button?.sendAction(on: [.leftMouseDown, .rightMouseDown])
        menu.autoenablesItems = false
        menu.delegate = self

        hotKey = HotKey { [weak self] in self?.toggle() }
        if !hotKey.register(.saved) { shortcutUnavailable(.saved) }

        // Needed to read the selection in other apps; macOS shows its own prompt.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    /// Click shows large type; option-click or right-click opens the menu.
    @objc private func statusItemClicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseDown || event?.modifierFlags.contains(.option) == true {
            // Attached only while open, otherwise every click would open it.
            statusItem.menu = menu
            statusItem.button?.performClick(nil)
            statusItem.menu = nil
        } else if !panel.wasJustDismissed {
            toggle()
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        add(menu, "Show Large Type   \(Shortcut.saved.display)", #selector(toggle))
        menu.addItem(.separator())
        if !AXIsProcessTrusted() {
            add(menu, "Allow Reading Selected Text…", #selector(openAccessibility))
        }
        add(menu, "Settings…", #selector(openSettings))
        add(menu, "Change Shortcut…", #selector(changeShortcut))
        add(menu, "Open at Login", #selector(toggleLogin)).state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(.separator())
        add(menu, "Quit LargeType", #selector(quit))
    }

    @discardableResult
    private func add(_ menu: NSMenu, _ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        menu.addItem(item)
        return item
    }

    @objc private func toggle() {
        if panel.isVisible { return panel.close() }
        guard !isReading else { return }
        isReading = true
        Task {
            defer { isReading = false }
            if let (text, source) = await Selection.currentText() {
                panel.show(text: text, source: source)
            } else {
                NSSound.beep()
            }
        }
    }

    @objc private func openSettings() { settings.show() }

    @objc private func openAccessibility() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch {
            alert("Couldn't change Open at Login", error.localizedDescription)
        }
    }

    @objc private func changeShortcut() {
        hotKey.unregister()
        let old = Shortcut.saved
        var picked = old
        let label = NSTextField(labelWithString: old.display)
        label.font = .systemFont(ofSize: 26, weight: .medium)
        label.alignment = .center
        label.frame = NSRect(x: 0, y: 0, width: 230, height: 36)
        let box = NSAlert()
        box.messageText = "Press the new shortcut"
        box.informativeText = "Include ⌘, ⌥ or ⌃."
        box.accessoryView = label
        box.addButton(withTitle: "Save")
        box.addButton(withTitle: "Cancel")
        let monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard let s = Shortcut(event: event) else { return event }
            picked = s
            label.stringValue = s.display
            return nil
        }
        NSApp.activate(ignoringOtherApps: true)
        let save = box.runModal() == .alertFirstButtonReturn
        if let monitor { NSEvent.removeMonitor(monitor) }

        if save, hotKey.register(picked) {
            Shortcut.saved = picked
        } else {
            if save { shortcutUnavailable(picked) }
            hotKey.register(old)
        }
    }

    private func shortcutUnavailable(_ s: Shortcut) {
        alert("\(s.display) isn't available", "Another app is using it. Pick a different one with Change Shortcut in the LargeType menu.")
    }

    private func alert(_ title: String, _ detail: String) {
        let a = NSAlert()
        a.messageText = title
        a.informativeText = detail
        NSApp.activate(ignoringOtherApps: true)
        a.runModal()
    }

    @objc private func quit() { NSApp.terminate(nil) }
}

/// Dev aid: LargeType --snapshot "text" out.png [theme] draws the panel to a file and exits.
/// The theme "settings" draws the settings window instead.
@MainActor
func snapshot(_ text: String, to path: String, theme name: String) {
    let theme = Theme(rawValue: name) ?? .standard
    let (view, panelSize) = PanelController.makeView(text: text, source: .clipboard, theme: theme, screen: NSRect(x: 0, y: 0, width: 3840, height: 1575)) {}
    let host = NSHostingView(rootView: name == "settings" ? AnyView(SettingsView()) : AnyView(view))
    let size = name == "settings" ? host.fittingSize : panelSize
    host.frame = NSRect(origin: .zero, size: size)
    let window = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.appearance = NSAppearance(named: theme.isDark ? .darkAqua : .aqua)
    window.contentView = host
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.3))
    let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
    host.cacheDisplay(in: host.bounds, to: rep)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    let args = CommandLine.arguments
    if args.count >= 4, args[1] == "--snapshot" {
        snapshot(args[2], to: args[3], theme: args.count > 4 ? args[4] : "")
        exit(0)
    }
    let delegate = AppDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}
