import SwiftUI

@MainActor
final class OverlayModel: ObservableObject {
    @Published var appName = ""
    @Published var appIcon: NSImage?
    @Published var columns: [[ShortcutGroup]] = []
    @Published var activeModifiers: NSEvent.ModifierFlags = [.command]
    @Published var visible = false
}

struct ShortcutOverlayView: View {
    @ObservedObject var model: OverlayModel

    private let columnWidth: CGFloat = 252

    var body: some View {
        // 小さなガラス要素（ヘッダー・キーキャップ）をまとめて、ガラス同士が自然に溶け合うようにする
        GlassEffectContainer(spacing: 8) {
            VStack(alignment: .leading, spacing: 18) {
                header
                HStack(alignment: .top, spacing: 20) {
                    ForEach(model.columns.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(model.columns[i]) { group in
                                groupView(group)
                            }
                        }
                        .frame(width: columnWidth, alignment: .topLeading)
                    }
                }
            }
            .padding(24)
        }
        .glassEffect(.regular, in: .rect(cornerRadius: 28))
        .scaleEffect(model.visible ? 1.0 : 0.97)
        .opacity(model.visible ? 1 : 0)
        .animation(.easeOut(duration: 0.15), value: model.visible)
    }

    private var header: some View {
        HStack(spacing: 8) {
            if let icon = model.appIcon {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: 24, height: 24)
            }
            Text(model.appName)
                .font(.headline)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .glassEffect(.regular, in: .capsule)
    }

    private func groupView(_ group: ShortcutGroup) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(group.menuTitle)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.bottom, 2)
            ForEach(group.items) { item in
                row(item)
            }
        }
    }

    private func row(_ item: ShortcutItem) -> some View {
        // ⌘に加えて押している修飾キー（⇧⌥⌃）がある間だけ強調
        let extras = model.activeModifiers.subtracting(.command)
        let emphasis = !extras.isEmpty
        let match = item.modifiers.isSuperset(of: extras)

        return HStack(spacing: 8) {
            Text(item.title)
                .font(.callout)
                .lineLimit(1)
            Spacer(minLength: 6)
            HStack(spacing: 3) {
                ForEach(Array(item.keycaps.enumerated()), id: \.offset) { _, cap in
                    keycap(cap)
                }
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 1)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.accentColor.opacity(emphasis && match ? 0.22 : 0))
        )
        .opacity(emphasis && !match ? 0.3 : 1)
        .animation(.easeOut(duration: 0.12), value: emphasis)
        .animation(.easeOut(duration: 0.12), value: match)
    }

    private func keycap(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium, design: .monospaced))
            .frame(minWidth: 18)
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .glassEffect(.clear, in: .rect(cornerRadius: 6))
    }
}
