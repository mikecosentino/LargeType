import AppKit
import SwiftUI

/// Takes key presses without activating the app, so the original app keeps its selection.
final class LargeTypePanel: NSPanel {
    var onClose: () -> Void = {}
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { onClose() }
    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 36, 49, 53, 76: onClose() // return, space, esc, enter
        default: super.keyDown(with: event)
        }
    }
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.modifierFlags.contains(.command), event.charactersIgnoringModifiers == "w" {
            onClose()
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}

@MainActor
final class PanelController: NSObject, NSWindowDelegate {
    private var panel: LargeTypePanel?
    private var dismissedAt = Date.distantPast
    var isVisible: Bool { panel != nil }
    /// True when the current click already closed the panel, so the menu bar icon doesn't reopen it.
    var wasJustDismissed: Bool { Date().timeIntervalSince(dismissedAt) < 0.3 }

    static func makeView(text: String, source: TextSource, theme: Theme, screen: NSRect, onDone: @escaping () -> Void) -> (LargeTypeView, NSSize) {
        let maxWidth = (screen.width * 0.6).rounded()
        let maxTiles = screen.height * 0.85 - LargeTypeView.chromeHeight
        let layout = TextLayout(text: text, width: maxWidth - LargeTypeView.padding * 2, maxHeight: maxTiles)
        // Hug the widest row, between the minimum and 60% of the screen.
        let width = min(maxWidth, max(LargeTypeView.minWidth, (layout.width + LargeTypeView.padding * 2).rounded(.up)))
        let height = LargeTypeView.chromeHeight + min(layout.height, maxTiles)
        return (LargeTypeView(layout: layout, source: source, theme: theme, onDone: onDone), NSSize(width: width, height: height.rounded(.up)))
    }

    func show(text: String, source: TextSource) {
        close()
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? NSScreen.main else { return }
        let area = screen.visibleFrame
        let theme = Theme.saved
        let (view, size) = Self.makeView(text: text, source: source, theme: theme, screen: area) { [weak self] in self?.close() }

        let frame = NSRect(x: area.midX - size.width / 2, y: area.midY - size.height / 2, width: size.width, height: size.height)
        let p = LargeTypePanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.onClose = { [weak self] in self?.close() }
        p.isReleasedWhenClosed = false
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        p.level = .modalPanel
        p.hidesOnDeactivate = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.appearance = NSAppearance(named: theme.isDark ? .darkAqua : .aqua)
        let host = NSHostingView(rootView: view)
        host.sizingOptions = []
        p.contentView = host
        p.setFrame(frame, display: true)
        p.delegate = self
        panel = p
        p.makeKeyAndOrderFront(nil)
        p.invalidateShadow()
    }

    func close() {
        guard let p = panel else { return }
        panel = nil
        p.delegate = nil
        p.orderOut(nil)
    }

    // Clicking anywhere else dismisses it.
    func windowDidResignKey(_ notification: Notification) {
        dismissedAt = Date()
        close()
    }
}
