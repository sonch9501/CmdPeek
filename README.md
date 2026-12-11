# CmdPeek

⌘キーを約1秒押し続けると、前面アプリのメニューバーからショートカット一覧を表示する macOS 用アプリ（MVP・個人用）。

- 対象: macOS 27 以降（Liquid Glass 前提）
- 配布: DMG 直配布
- 名前は仮。必要に応じて変更

## ファイル構成

```
CmdPeek/
├── CmdPeek/
│   ├── CmdPeekApp.swift          # エントリポイント、メニューバー常駐
│   ├── HoldDetector.swift        # ⌘長押し検出
│   ├── MenuReader.swift          # Accessibility API でメニュー項目を読む
│   ├── ShortcutPanel.swift       # フローティング窓（NSPanel）
│   └── ShortcutOverlayView.swift # Liquid Glass の SwiftUI 表示
└── scripts/build_dmg.sh          # Release ビルド → DMG 作成
```

## Xcode プロジェクトの作り方（初回のみ）

1. Xcode で **File > New > Project > macOS > App**（Interface: SwiftUI、Language: Swift）を選び、名前を `CmdPeek` にする。
2. 自動生成された `CmdPeekApp.swift` と `ContentView.swift` を削除し、このリポジトリの `CmdPeek/*.swift` を追加する。
3. ターゲット設定:
   - **General > Minimum Deployments**: macOS 27.0
   - **Info**: `LSUIElement` = `YES`（Dock に出さないメニューバーアプリにする）
   - **Signing & Capabilities**: App Sandbox を削除（Accessibility で他アプリのメニューを読むため）。Hardened Runtime は有効のまま。
   - 署名は Developer ID を推奨（ad-hoc 署名だと再ビルドのたびにアクセシビリティ権限が外れることがある）。
4. `scripts/build_dmg.sh` に実行権限を付けて実行する: `chmod +x scripts/build_dmg.sh`

## 初回起動後

システム設定 > プライバシーとセキュリティ > **アクセシビリティ** で CmdPeek を許可する。許可後、他アプリで ⌘ を1秒押すと一覧が出る。

## 既知の制限（MVP）

- 矢印キーやTabなど、`AXMenuItemCmdChar` が空の特殊キーは一覧に出ない（`AXMenuItemCmdVirtualKey` の対応は次段階）。
- 検索機能、表示遅延の設定、アプリ別の並べ替えは未実装。
- ⌘を押したまま別キーを押すと、表示は閉じる。
- 動作確認は実機の macOS 27 で必要。Linux 環境ではビルドできないため、コードは未コンパイル。
