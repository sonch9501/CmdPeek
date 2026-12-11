import AppKit

/// ⌘キーだけを一定時間押し続けたとき onHold、⌘を離したとき onRelease を呼ぶ。
/// 表示中に他の修飾キー（⇧⌥⌃）が押された／離された場合は onModifiers で通知する。
@MainActor
final class HoldDetector {
    var holdDuration: TimeInterval = 0.4
    var onHold: (() -> Void)?
    var onRelease: (() -> Void)?
    var onModifiers: ((NSEvent.ModifierFlags) -> Void)?

    private var timer: Timer?
    private var isShowing = false
    private var monitors: [Any] = []

    func start() {
        // 入力監視: 許可済みなら何もしない。未許可のときだけ確認を出す
        if !CGPreflightListenEventAccess() { _ = CGRequestListenEventAccess() }
        NSLog("CmdPeek: HoldDetector.start ax=\(AXIsProcessTrusted()) listen=\(CGPreflightListenEventAccess())")

        if let m = NSEvent.addGlobalMonitorForEvents(matching: [.flagsChanged], handler: { [weak self] event in
            let flags = event.modifierFlags
            Task { @MainActor in self?.handleFlags(flags) }
        }) {
            monitors.append(m)
        }
        if let m = NSEvent.addGlobalMonitorForEvents(matching: [.keyDown], handler: { [weak self] _ in
            Task { @MainActor in self?.handleOtherKey() }
        }) {
            monitors.append(m)
        }
        if let m = NSEvent.addLocalMonitorForEvents(matching: [.flagsChanged], handler: { [weak self] event in
            let flags = event.modifierFlags
            Task { @MainActor in self?.handleFlags(flags) }
            return event
        }) {
            monitors.append(m)
        }
    }

    func stop() {
        monitors.forEach { NSEvent.removeMonitor($0) }
        monitors.removeAll()
        cancelTimer()
    }

    private func handleFlags(_ flags: NSEvent.ModifierFlags) {
        let relevant = flags.intersection([.command, .shift, .option, .control])

        if isShowing {
            if relevant.contains(.command) {
                onModifiers?(relevant)          // 表示中: 修飾キーの変化を通知
            } else {
                isShowing = false               // ⌘を離した
                onRelease?()
            }
            return
        }

        if relevant == .command {
            guard timer == nil else { return }
            timer = Timer.scheduledTimer(withTimeInterval: holdDuration, repeats: false) { [weak self] _ in
                Task { @MainActor in self?.fire() }
            }
        } else {
            cancelTimer()                        // ⌘以外が混ざった／離した
        }
    }

    private func handleOtherKey() {
        // ⌘+キー（例: ⌘C）を押したら一覧は出さない・出ていれば閉じる
        cancelTimer()
        if isShowing {
            isShowing = false
            onRelease?()
        }
    }

    private func fire() {
        NSLog("CmdPeek: hold fired")
        timer = nil
        isShowing = true
        onHold?()
    }

    private func cancelTimer() {
        timer?.invalidate()
        timer = nil
    }
}
