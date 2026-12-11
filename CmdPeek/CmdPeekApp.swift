import SwiftUI
import AppKit

@main
struct CmdPeekApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra {
            Button(MenuReader.isTrusted ? "アクセシビリティ: 許可済み" : "アクセシビリティ権限を許可…") {
                MenuReader.requestTrust()
            }
            Button(CGPreflightListenEventAccess() ? "入力監視: 許可済み" : "入力監視権限を許可…") {
                _ = CGRequestListenEventAccess()
            }
            Divider()
            Button("終了") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        } label: {
            Image("MenuBarIcon")   // テンプレート画像（ライト／ダークに自動追従）
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let detector = HoldDetector()
    private let panel = ShortcutPanelController()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // 許可済みなら何も出さない。未許可のときだけ、起動時に1回だけ確認を出す
        if !MenuReader.isTrusted {
            MenuReader.requestTrust()
        }
        detector.onHold = { [weak self] in self?.showForFrontmostApp() }
        detector.onRelease = { [weak self] in self?.panel.hide() }
        detector.onModifiers = { [weak self] flags in self?.panel.updateModifiers(flags) }
        detector.start()
    }

    /// 未許可時に設定画面を開くのは起動ごとに1回まで
    private var didOpenSettings = false

    private func showForFrontmostApp() {
        let front = NSWorkspace.shared.frontmostApplication
        NSLog("CmdPeek: show trusted=\(MenuReader.isTrusted) front=\(front?.localizedName ?? "nil")")
        if !MenuReader.isTrusted {
            // 未許可のときだけ、起動ごとに1回だけ設定画面を開く（毎回は出さない）
            if !didOpenSettings,
               let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                didOpenSettings = true
                NSWorkspace.shared.open(url)
            }
            return
        }
        guard let app = front,
              app.processIdentifier != ProcessInfo.processInfo.processIdentifier
        else { return }

        let groups = MenuReader.shortcuts(for: app)
        NSLog("CmdPeek: groups=\(groups.count) items=\(groups.reduce(0) { $0 + $1.items.count })")
        panel.show(groups: groups, appName: app.localizedName ?? "", icon: app.icon)
    }
}
