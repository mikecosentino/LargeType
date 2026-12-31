import AppKit
import ApplicationServices

struct TextSource {
    let label: String
    let icon: NSImage

    static func selection(in app: NSRunningApplication?) -> TextSource {
        TextSource(label: "Selected in \(app?.localizedName ?? "app")", icon: app?.icon ?? symbol("text.cursor"))
    }
    static var clipboard: TextSource { TextSource(label: "Clipboard", icon: symbol("doc.on.clipboard")) }

    private static func symbol(_ name: String) -> NSImage {
        let config = NSImage.SymbolConfiguration(pointSize: 60, weight: .regular)
            .applying(.init(paletteColors: [.systemGray]))
        return NSImage(systemSymbolName: name, accessibilityDescription: nil)?.withSymbolConfiguration(config) ?? NSImage()
    }
}

@MainActor
enum Selection {
    /// The selected text, or the clipboard's text when nothing is selected.
    static func currentText() async -> (String, TextSource)? {
        let app = NSWorkspace.shared.frontmostApplication
        let clipboard = NSPasteboard.general.string(forType: .string)
        if AXIsProcessTrusted(), let app {
            if let text = usable(accessibilitySelection(app)) { return (text, .selection(in: app)) }
            if copyIsAvailable(app), let text = usable(await copySelection()) { return (text, .selection(in: app)) }
        }
        return usable(clipboard).map { ($0, .clipboard) }
    }

    private static func usable(_ s: String?) -> String? {
        guard let s, !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return s
    }

    private static func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success ? value : nil
    }

    private static func element(_ value: CFTypeRef?) -> AXUIElement? {
        guard let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return (value as! AXUIElement)
    }

    private static func appElement(_ app: NSRunningApplication) -> AXUIElement {
        let e = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(e, 0.3)
        return e
    }

    private static func accessibilitySelection(_ app: NSRunningApplication) -> String? {
        guard let focused = element(attribute(appElement(app), kAXFocusedUIElementAttribute)) else { return nil }
        return attribute(focused, kAXSelectedTextAttribute) as? String
    }

    /// False only when the app's own Copy menu item is greyed out, which avoids an error beep.
    private static func copyIsAvailable(_ app: NSRunningApplication) -> Bool {
        guard let bar = element(attribute(appElement(app), kAXMenuBarAttribute)),
              let menus = attribute(bar, kAXChildrenAttribute) as? [AXUIElement] else { return true }
        // Apple, app, File, Edit: Copy is always near the front.
        for menu in menus.dropFirst(2).prefix(3) {
            guard let list = (attribute(menu, kAXChildrenAttribute) as? [AXUIElement])?.first,
                  let items = attribute(list, kAXChildrenAttribute) as? [AXUIElement] else { continue }
            for item in items where (attribute(item, kAXMenuItemCmdCharAttribute) as? String) == "C"
                && (attribute(item, kAXMenuItemCmdModifiersAttribute) as? Int) == 0 {
                return (attribute(item, kAXEnabledAttribute) as? Bool) ?? true
            }
        }
        return true
    }

    /// For apps that don't expose their selection: press ⌘C, read it, put the old clipboard back.
    private static func copySelection() async -> String? {
        // The shortcut's own modifiers would otherwise mix into ⌘C.
        for _ in 0..<50 {
            if NSEvent.modifierFlags.intersection([.command, .option, .control, .shift]).isEmpty { break }
            try? await Task.sleep(for: .milliseconds(20))
        }
        let board = NSPasteboard.general
        let saved: [NSPasteboardItem] = (board.pasteboardItems ?? []).map { item in
            let copy = NSPasteboardItem()
            for type in item.types { if let data = item.data(forType: type) { copy.setData(data, forType: type) } }
            return copy
        }
        let before = board.changeCount
        let source = CGEventSource(stateID: .privateState)
        for down in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: 8, keyDown: down) // C
            event?.flags = .maskCommand
            event?.post(tap: .cghidEventTap)
        }
        for _ in 0..<20 {
            try? await Task.sleep(for: .milliseconds(20))
            if board.changeCount != before { break }
        }
        guard board.changeCount != before else { return nil }
        try? await Task.sleep(for: .milliseconds(30)) // let the app finish writing
        let text = copiedWithoutSelection(board) ? nil : board.string(forType: .string)
        board.clearContents()
        if !saved.isEmpty { board.writeObjects(saved) }
        return text
    }

    /// VS Code and its forks copy the whole line when nothing is selected, and say so here.
    private static func copiedWithoutSelection(_ board: NSPasteboard) -> Bool {
        guard let data = board.data(forType: .init("org.chromium.web-custom-data")),
              let marker = "\"isFromEmptySelection\":true".data(using: .utf16LittleEndian) else { return false }
        return data.range(of: marker) != nil
    }
}
