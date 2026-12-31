import AppKit
import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: SettingsModel

    var body: some View {
        let current = model.theme
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                ForEach(Theme.allCases) { option in
                    Button { model.pick(option) } label: { card(option, selected: option == current) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.name)
                        .accessibilityAddTraits(option == current ? .isSelected : [])
                }
            }
            Divider()
            HStack {
                Text("Shortcut")
                Spacer()
                Button(action: model.startRecording) {
                    Text(model.isRecording ? "Press new keys…" : model.shortcut.display).frame(minWidth: 110)
                }
                .help("Click, then press the new shortcut. Esc cancels.")
            }
            HStack {
                Text("Open at Login")
                Spacer()
                Toggle("Open at Login", isOn: Binding(get: { model.opensAtLogin }, set: { model.setOpensAtLogin($0) }))
                    .toggleStyle(.switch)
                    .labelsHidden()
            }
            // Always takes up a line, so the window doesn't need to resize.
            Text(model.message ?? " ")
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(width: 464)
        .padding([.top, .horizontal], 24)
        .padding(.bottom, 14)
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
final class SettingsController: NSObject, NSWindowDelegate {
    private let model: SettingsModel
    private var window: NSWindow?

    init(hotKey: HotKey) { model = SettingsModel(hotKey: hotKey) }

    func show() {
        model.message = nil
        model.refresh()
        if window == nil {
            let host = NSHostingView(rootView: SettingsView(model: model))
            let w = ClosableWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize),
                                   styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.title = "LargeType Settings"
            w.isReleasedWhenClosed = false
            w.contentView = host
            w.delegate = self
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    // Leaving the window mid-recording puts the old shortcut back.
    func windowDidResignKey(_ notification: Notification) { model.stopRecording() }
    func windowWillClose(_ notification: Notification) { model.stopRecording() }
}
