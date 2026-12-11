import AppKit
import ApplicationServices

struct ShortcutItem: Identifiable {
    let id = UUID()
    let title: String
    let keycaps: [String]                 // 例: ["⇧", "⌘", "C"]
    let modifiers: NSEvent.ModifierFlags  // 例: [.shift, .command]
}

struct ShortcutGroup: Identifiable {
    let id = UUID()
    let menuTitle: String
    let items: [ShortcutItem]
}

/// 前面アプリのメニューバーを Accessibility API で読み取り、ショートカット一覧を作る。
enum MenuReader {
    static var isTrusted: Bool { AXIsProcessTrusted() }

    static func requestTrust() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    static func shortcuts(for app: NSRunningApplication) -> [ShortcutGroup] {
        let axApp = AXUIElementCreateApplication(app.processIdentifier)
        guard let menuBar: AXUIElement = attr(axApp, kAXMenuBarAttribute as CFString) else { return [] }

        let barItems: [AXUIElement] = attr(menuBar, kAXChildrenAttribute as CFString) ?? []
        var groups: [ShortcutGroup] = []

        for barItem in barItems {
            let menuTitle: String = attr(barItem, kAXTitleAttribute as CFString) ?? ""
            let subs: [AXUIElement] = attr(barItem, kAXChildrenAttribute as CFString) ?? []
            guard let menu = subs.first else { continue }

            var items: [ShortcutItem] = []
            collect(menu: menu, into: &items)
            if !items.isEmpty {
                groups.append(ShortcutGroup(menuTitle: menuTitle, items: items))
            }
        }
        return groups
    }

    private static func collect(menu: AXUIElement, into items: inout [ShortcutItem]) {
        let children: [AXUIElement] = attr(menu, kAXChildrenAttribute as CFString) ?? []

        for child in children {
            let title: String = attr(child, kAXTitleAttribute as CFString) ?? ""
            if title.isEmpty { continue } // 区切り線など

            // サブメニューがあれば再帰
            let subs: [AXUIElement] = attr(child, kAXChildrenAttribute as CFString) ?? []
            if let sub = subs.first {
                collect(menu: sub, into: &items)
                continue
            }

            guard let char: String = attr(child, kAXMenuItemCmdCharAttribute as CFString),
                  !char.isEmpty else { continue }
            let modifiers: Int = attr(child, kAXMenuItemCmdModifiersAttribute as CFString) ?? 0
            let f = format(char: char, modifiers: modifiers)
            items.append(ShortcutItem(title: title, keycaps: f.keycaps, modifiers: f.flags))
        }
    }

    /// AXMenuItemCmdModifiers のビット: Shift=1<<0, Option=1<<1, Control=1<<2, NoCommand=1<<3
    static func format(char: String, modifiers m: Int) -> (keycaps: [String], flags: NSEvent.ModifierFlags) {
        var caps: [String] = []
        var flags: NSEvent.ModifierFlags = []
        if m & 4 != 0 { caps.append("⌃"); flags.insert(.control) }
        if m & 2 != 0 { caps.append("⌥"); flags.insert(.option) }
        if m & 1 != 0 { caps.append("⇧"); flags.insert(.shift) }
        if m & 8 == 0 { caps.append("⌘"); flags.insert(.command) }
        caps.append(char.uppercased())
        return (caps, flags)
    }

    private static func attr<T>(_ element: AXUIElement, _ name: CFString) -> T? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name, &value) == .success else { return nil }
        return value as? T
    }
}
