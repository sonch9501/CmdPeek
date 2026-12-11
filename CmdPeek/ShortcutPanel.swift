import AppKit
import SwiftUI

/// フォーカスを奪わない、枠なし・透明のフローティング窓にショートカット一覧を表示する。
@MainActor
final class ShortcutPanelController {
    let model = OverlayModel()
    private var panel: NSPanel?

    private let columnWidth: CGFloat = 252
    private let columnSpacing: CGFloat = 20
    private let outerPadding: CGFloat = 24

    func show(groups: [ShortcutGroup], appName: String, icon: NSImage?) {
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let maxHeight = screen.visibleFrame.height * 0.9

        model.appName = appName
        model.appIcon = icon
        model.activeModifiers = [.command]
        model.columns = layoutColumns(groups, maxHeight: maxHeight)
        model.visible = false

        let panel = self.panel ?? makePanel()
        let host = NSHostingView(rootView: ShortcutOverlayView(model: model))
        panel.contentView = host
        let size = host.fittingSize
        panel.setContentSize(size)
        let vf = screen.visibleFrame
        panel.setFrameOrigin(NSPoint(x: vf.midX - size.width / 2, y: vf.midY - size.height / 2))
        panel.orderFrontRegardless()
        self.panel = panel

        // 0.15秒のフェード＋わずかな拡大
        DispatchQueue.main.async { [model] in model.visible = true }
    }

    func updateModifiers(_ flags: NSEvent.ModifierFlags) {
        model.activeModifiers = flags
    }

    func hide() {
        model.visible = false
        panel?.orderOut(nil)   // 閉じるときは即時
    }

    // MARK: - レイアウト（スクロールなし・列数は 3〜6 で自動調整）

    private func estimatedHeight(_ g: ShortcutGroup) -> CGFloat {
        22 + CGFloat(g.items.count) * 22 + 16
    }

    private func layoutColumns(_ groups: [ShortcutGroup], maxHeight: CGFloat) -> [[ShortcutGroup]] {
        let chrome: CGFloat = outerPadding * 2 + 60     // 余白 + ヘッダー
        let available = maxHeight - chrome
        let total = groups.reduce(0) { $0 + estimatedHeight($1) }

        var best: [[ShortcutGroup]] = [groups]
        for n in 3...6 {
            let target = total / CGFloat(n)
            var cols: [[ShortcutGroup]] = [[]]
            var h: CGFloat = 0
            for g in groups {
                let gh = estimatedHeight(g)
                if !cols[cols.count - 1].isEmpty, h + gh > target * 1.15, cols.count < n {
                    cols.append([]); h = 0
                }
                cols[cols.count - 1].append(g)
                h += gh
            }
            best = cols
            let tallest = cols.map { $0.reduce(0) { $0 + estimatedHeight($1) } }.max() ?? 0
            if tallest <= available { break }
        }
        return best
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 760, height: 520),
            styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        return panel
    }
}
