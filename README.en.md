<div align="center">

<img src="docs/assets/icon.png" alt="CmdPeek icon" width="128">

# CmdPeek

**Hold ⌘. See every shortcut.**

A tiny macOS menu bar app: press and hold the Command key for about a second,<br>
and a Liquid Glass panel shows every keyboard shortcut of the app you're using.

[日本語](README.md) · [English](README.en.md)

![macOS 27+](https://img.shields.io/badge/macOS-27%2B-000000?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)
![Status](https://img.shields.io/badge/status-MVP-orange)

</div>

---

## Why?

Every Mac app has dozens of shortcuts hidden in its menus. You know they exist, but opening each menu
to look them up breaks your flow. Older tools that solve this feel dated next to modern macOS.

**CmdPeek** brings the "hold ⌘ to peek" idea to the Liquid Glass era — native SwiftUI, a floating glass
panel, and nothing to configure.

## How it works

1. Hold **⌘** for ~1 second in any app.
2. CmdPeek reads the front app's menu bar through the macOS Accessibility API.
3. Every menu item that has a shortcut appears, grouped by menu, in a floating glass panel.
4. Release ⌘ (or press another key) and it disappears.

It works with **any app that puts its shortcuts in the menu bar** — no per-app setup, no shortcut database.

## Features

- ⌘ long-press detection that stays out of the way of normal ⌘ shortcuts
- Live shortcut list read from the app itself, so it's always up to date
- Grouped by menu (File, Edit, View…) in multiple columns
- Native **Liquid Glass** look (SwiftUI + `NSPanel`)
- Menu bar only — no Dock icon, no windows

## Build & install

**Requirements:** macOS 27 or later, Xcode with the macOS 27 SDK.

```bash
git clone https://github.com/sonch9501/CmdPeek.git
cd CmdPeek
open CmdPeek.xcodeproj        # set your own Signing Team, then Run
```

Or build a DMG:

```bash
chmod +x scripts/build_dmg.sh
./scripts/build_dmg.sh        # → dist/CmdPeek.dmg
```

> Signing with a Developer ID is recommended. With ad-hoc signing, macOS may reset the Accessibility permission after each rebuild.

### First launch

Open **System Settings → Privacy & Security → Accessibility** and allow **CmdPeek**.
Then hold ⌘ in any app.

App Sandbox is disabled on purpose: reading another app's menus requires Accessibility access, which the sandbox blocks.

## Project structure

```text
CmdPeek/
├── CmdPeekApp.swift           # entry point, menu bar extra
├── HoldDetector.swift         # ⌘ long-press detection
├── MenuReader.swift           # reads menu items via the Accessibility API
├── ShortcutPanel.swift        # floating NSPanel
└── ShortcutOverlayView.swift  # Liquid Glass SwiftUI view
scripts/build_dmg.sh           # Release build → DMG
```

## Roadmap

- [ ] Special keys (arrows, Tab, Return…) via `AXMenuItemCmdVirtualKey`
- [ ] Search inside the panel
- [ ] Adjustable hold delay
- [ ] Per-app ordering and favorites

## Known limitations

- Shortcuts whose key has no character (`AXMenuItemCmdChar` empty — arrows, Tab, etc.) are not shown yet.
- Pressing another key while holding ⌘ closes the panel.
- Shortcuts that an app doesn't expose in its menu bar can't be detected.

## Contributing

Issues and pull requests are welcome — especially for special-key support and search.
If CmdPeek saves you a trip to the menu bar, a ⭐ helps others find it.
