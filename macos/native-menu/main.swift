import AppKit
import ApplicationServices

let identifiers = ["wifi": "com.apple.menuextra.wifi", "bluetooth": "com.apple.menuextra.bluetooth", "notifications": "com.apple.menuextra.clock"]
func target(_ arguments: [String]) -> String? {
    guard arguments.count == 3, arguments[1] == "--toggle",
          identifiers[arguments[2]] != nil else { return nil }
    return arguments[2]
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
func notificationShortcut() -> Bool {
    guard let down = CGEvent(keyboardEventSource: nil, virtualKey: 45, keyDown: true),
          let up = CGEvent(keyboardEventSource: nil, virtualKey: 45, keyDown: false) else { return false }
    down.flags = .maskSecondaryFn
    up.flags = .maskSecondaryFn
    down.post(tap: .cghidEventTap)
    up.post(tap: .cghidEventTap)
    return true
}

func record(_ control: String, _ error: String?) {
    if let error { fputs("Native menu: \(error)\n", stderr) }
    let directory = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".local/state/dotfiles/native-menu")
    do {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let result: [String: Any] = ["control": control, "ok": error == nil, "error": error ?? "", "timestamp": Date().timeIntervalSince1970]
        try JSONSerialization.data(withJSONObject: result, options: [.sortedKeys]).write(to: directory.appendingPathComponent("last-result.json"), options: .atomic)
    } catch { fputs("Native menu: could not save result: \(error)\n", stderr) }
}
@discardableResult func toggle(_ control: String) -> Bool {
    guard let identifier = identifiers[control] else { record(control, "Unsupported control"); return false }
    guard AXIsProcessTrusted() else {
        record(control, "Enable OmniWM in System Settings > Privacy & Security > Accessibility.")
        return false
    }
    if control == "notifications" {
        // shortcut: Fn+N follows keyboard focus, not the bell's display.
        // Replace this when a reliable display-targeted native API is available.
        let submitted = notificationShortcut()
        record(control, submitted ? nil : "Could not send the Notification Center shortcut")
        return submitted
    }
    guard let item = find(identifier) else { record(control, "Native menu item is missing or ambiguous"); return false }
    let result = AXUIElementPerformAction(item, kAXPressAction as CFString)
    record(control, result == .success ? nil : "Accessibility action failed: \(result.rawValue)")
    return result == .success
}
if CommandLine.arguments == [CommandLine.arguments[0], "--self-test"] {
    for control in identifiers.keys { precondition(target(["helper", "--toggle", control]) == control) }
    for arguments in [["helper"], ["helper", "--toggle"], ["helper", "--toggle", "unknown"],
                      ["helper", "--toggle", "wifi; exit"], ["helper", "--toggle", "wifi", "extra"]] {
        precondition(target(arguments) == nil)
    }
    print("Native menu argument validation passed")
} else if let control = target(CommandLine.arguments) {
    exit(toggle(control) ? 0 : 1)
} else {
    fputs("Usage: dotfiles-native-menu --toggle wifi|bluetooth|notifications\n", stderr)
    exit(64)
}
