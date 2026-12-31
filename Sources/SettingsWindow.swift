import AppKit
import SwiftUI

struct SettingsView: View {
    // Held here because @AppStorage missed some updates, leaving the highlight behind.
    @State private var theme = Theme.saved

    var body: some View {
        let current = theme
        HStack(spacing: 16) {
            ForEach(Theme.allCases) { option in
                Button {
                    theme = option
                    Theme.saved = option
                } label: { card(option, selected: option == current) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(option.name)
                    .accessibilityAddTraits(option == current ? .isSelected : [])
            }
        }
        .padding(24)
        .fixedSize()
    }

    private func card(_ option: Theme, selected: Bool) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(Array("Ab1-"), id: \.self) { c in
                    Text(String(c))
                        .font(.system(size: 21, weight: .semibold, design: .monospaced))
                        .foregroundStyle(option.color(CharKind(c)))
                        .frame(width: 28, height: 40)
                        .overlay(alignment: .leading) {
                            if c != "A" { Rectangle().fill(option.line(0.07)).frame(width: 1) }
                        }
                }
            }
            .background(option.tile, in: RoundedRectangle(cornerRadius: 5))
            .frame(width: 144, height: 88)
            .background(option.background, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(selected ? Color.accentColor : Color.gray.opacity(0.35), lineWidth: selected ? 3 : 1)
            }
            Text(option.name).fontWeight(selected ? .semibold : .regular)
        }
        .contentShape(Rectangle())
    }
}

/// The app has no main menu, so ⌘W and Esc are handled here.
private final class ClosableWindow: NSWindow {
    override func cancelOperation(_ sender: Any?) { close() }
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.modifierFlags.contains(.command), event.charactersIgnoringModifiers == "w" {
            close()
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}

@MainActor
final class SettingsController {
    private var window: NSWindow?

    func show() {
        if window == nil {
            let host = NSHostingView(rootView: SettingsView())
            let w = ClosableWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize),
                                   styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.title = "LargeType Settings"
            w.isReleasedWhenClosed = false
            w.contentView = host
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
