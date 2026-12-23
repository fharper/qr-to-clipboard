import AppKit
import UserNotifications

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        UNUserNotificationCenter.current().delegate = self
        Task { @MainActor in
            await scan()
            NSApp.terminate(nil)
        }
    }

    // Show the banner even though the app is technically in the foreground.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    @MainActor
    func scan() async {
        guard CGPreflightScreenCaptureAccess() else {
            CGRequestScreenCaptureAccess()
            await notify(
                "Screen Recording needed",
                "Allow QR to Clipboard in System Settings > Privacy & Security > Screen & System Audio Recording, then run it again."
            )
            return
        }

        let codes: [String]
        do {
            codes = QRScanner.codes(in: try await QRScanner.captureDisplays())
        } catch {
            await notify("Screen capture failed", error.localizedDescription)
            return
        }

        guard !codes.isEmpty else {
            await notify("No QR code found", "Nothing was copied.")
            return
        }
        guard let choice = codes.count == 1 ? codes[0] : pick(from: codes) else { return }

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(choice, forType: .string)
        await notify("Copied to clipboard", choice)
    }

    /// One button per QR code, plus Cancel (Escape). Returns nil when cancelled.
    @MainActor
    func pick(from codes: [String]) -> String? {
        let alert = NSAlert()
        alert.messageText = "\(codes.count) QR codes found"
        alert.informativeText = "Pick the one to copy."
        for code in codes {
            let button = alert.addButton(withTitle: shorten(code))
            button.toolTip = code
        }
        alert.addButton(withTitle: "Cancel")

        NSApp.activate()
        alert.window.level = .floating
        let index =
            alert.runModal().rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
        return codes.indices.contains(index) ? codes[index] : nil
    }

    func shorten(_ text: String, max: Int = 60) -> String {
        let oneLine = text.replacingOccurrences(of: "\n", with: " ")
        guard oneLine.count > max else { return oneLine }
        return oneLine.prefix(max / 2 - 1) + "…" + oneLine.suffix(max / 2 - 1)
    }

    func notify(_ title: String, _ body: String) async {
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        try? await center.add(
            UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
