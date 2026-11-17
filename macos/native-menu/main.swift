import AppKit
import ApplicationServices

// URL requests name a fixed control; no commands, paths or settings are accepted.
let identifiers = ["wifi": "com.apple.menuextra.wifi", "bluetooth": "com.apple.menuextra.bluetooth", "notifications": "com.apple.menuextra.clock"]
func target(_ url: URL) -> String? {
    guard url.scheme == "dotfiles-native-menu", let host = url.host,
          identifiers[host] != nil, url.path.isEmpty || url.path == "/",
          url.query == nil, url.fragment == nil, url.user == nil,
          url.password == nil, url.port == nil else { return nil }
    return host
}
func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else { return nil }
    return value
}
func find(_ identifier: String) -> AXUIElement? {
    for bundle in ["com.apple.MenuBarAgent", "com.apple.controlcenter"] {
        guard let process = NSRunningApplication.runningApplications(withBundleIdentifier: bundle).first else { continue }
        let root = AXUIElementCreateApplication(process.processIdentifier)
        AXUIElementSetMessagingTimeout(root, 1)
        guard let value = attribute(root, "AXExtrasMenuBar"), CFGetTypeID(value) == AXUIElementGetTypeID() else { continue }
        var pending = [value as! AXUIElement]
        var matches: [AXUIElement] = []
        var visited = 0
        while let element = pending.popLast(), visited < 256 {
            visited += 1
            if attribute(element, "AXIdentifier") as? String == identifier { matches.append(element) }
            pending += attribute(element, "AXChildren") as? [AXUIElement] ?? []
        }
        if matches.count == 1 { return matches[0] }
    }
    return nil
}
func record(_ control: String, _ error: String?) {
    let directory = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".local/state/dotfiles/native-menu")
    do {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let result: [String: Any] = ["control": control, "ok": error == nil, "error": error ?? "", "timestamp": Date().timeIntervalSince1970]
        try JSONSerialization.data(withJSONObject: result, options: [.sortedKeys]).write(to: directory.appendingPathComponent("last-result.json"), options: .atomic)
    } catch { fputs("Native menu: could not save result: \(error)\n", stderr) }
}
@discardableResult func toggle(_ control: String, prompt: Bool) -> Bool {
    guard let identifier = identifiers[control] else { record(control, "Unsupported control"); return false }
    let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt] as CFDictionary
    guard AXIsProcessTrustedWithOptions(options) else {
        record(control, "Enable Dotfiles Native Menu in System Settings > Privacy & Security > Accessibility, then click again.")
        return false
    }
    if control == "notifications" {
        // Clock AXPress succeeds without opening Notification Center on macOS 27.2.
        // Fn+N is Apple's native toggle and works while OmniShell overlaps the bar.
        guard let down = CGEvent(keyboardEventSource: nil, virtualKey: 45, keyDown: true),
              let up = CGEvent(keyboardEventSource: nil, virtualKey: 45, keyDown: false) else {
            record(control, "Could not create Notification Center shortcut"); return false
        }
        down.flags = .maskSecondaryFn
        up.flags = .maskSecondaryFn
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
        record(control, nil)
        return true
    }
    guard let item = find(identifier) else { record(control, "Native menu item is missing or ambiguous"); return false }
    let result = AXUIElementPerformAction(item, kAXPressAction as CFString)
    record(control, result == .success ? nil : "Accessibility action failed: \(result.rawValue)")
    return result == .success
}
class Delegate: NSObject, NSApplicationDelegate {
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            if let control = target(url) { toggle(control, prompt: true) }
            else { record("invalid", "Invalid native menu URL") }
        }
    }
}
if CommandLine.arguments.contains("--self-test") {
    for control in identifiers.keys { precondition(target(URL(string: "dotfiles-native-menu://" + control)!) == control) }
    for value in ["https://wifi", "dotfiles-native-menu://unknown", "dotfiles-native-menu://wifi/path", "dotfiles-native-menu://wifi?cmd=x", "dotfiles-native-menu://user@wifi", "dotfiles-native-menu://wifi:123", "dotfiles-native-menu://wifi#x"] {
        precondition(target(URL(string: value)!) == nil)
    }
    print("Native menu URL validation passed")
} else if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--toggle" {
    exit(toggle(CommandLine.arguments[2], prompt: false) ? 0 : 1)
} else {
    let application = NSApplication.shared
    application.setActivationPolicy(.prohibited)
    let delegate = Delegate()
    application.delegate = delegate
    application.run()
}
