import AppKit
import ServiceManagement

@MainActor
final class SettingsModel: ObservableObject {
    @Published private(set) var theme = Theme.saved
    @Published private(set) var shortcut = Shortcut.saved
    @Published private(set) var isRecording = false
    @Published private(set) var opensAtLogin = false
    @Published var message: String?

    private let hotKey: HotKey
    private var monitor: Any?

    init(hotKey: HotKey) {
        self.hotKey = hotKey
        refresh()
    }

    /// Open at Login can also be changed in System Settings, so it's read again each time the window opens.
    func refresh() {
        opensAtLogin = SMAppService.mainApp.status == .enabled
    }

    func pick(_ theme: Theme) {
        self.theme = theme
        Theme.saved = theme
    }

    func startRecording() {
        guard !isRecording else { return stopRecording() }
        message = nil
        isRecording = true
        hotKey.unregister() // so pressing the current shortcut doesn't trigger it
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            MainActor.assumeIsolated { self?.record(event) }
            return nil
        }
    }

    private func record(_ event: NSEvent) {
        let escape = 53
        if let new = Shortcut(event: event) {
            if hotKey.register(new) {
                shortcut = new
                Shortcut.saved = new
            } else {
                message = "\(new.display) is used by another app. Try a different one."
            }
            stopRecording()
        } else if event.keyCode == escape {
            stopRecording()
        } else {
            message = "Include ⌘, ⌥ or ⌃."
        }
    }

    func stopRecording() {
        guard isRecording else { return }
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        isRecording = false
        hotKey.register(shortcut)
    }

    func setOpensAtLogin(_ on: Bool) {
        message = nil
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            if SMAppService.mainApp.status == .requiresApproval {
                message = "Allow LargeType in System Settings → General → Login Items."
            }
        } catch {
            message = "Couldn't change Open at Login: \(error.localizedDescription)"
        }
        refresh()
    }
}
