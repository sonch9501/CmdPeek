<div align="center">

<img src="docs/assets/icon.png" alt="CmdPeek アイコン" width="128">

# CmdPeek

**⌘ を長押し。ショートカットが全部見える。**

macOS のメニューバー常駐アプリ。Command キーを約1秒押し続けると、<br>
いま使っているアプリのキーボードショートカット一覧を Liquid Glass のパネルで表示します。

[English](README.md) · [日本語](README.ja.md)

![macOS 27+](https://img.shields.io/badge/macOS-27%2B-000000?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)
![Status](https://img.shields.io/badge/status-MVP-orange)

</div>

---

## なぜ？

Mac のアプリには、メニューの奥に何十ものショートカットが隠れています。あるのは知っていても、
いちいちメニューを開いて調べると作業が止まります。同じことをする既存ツールは、今の macOS の中では古く見えてしまいます。

**CmdPeek** は「⌘ 長押しでのぞく」体験を Liquid Glass の時代に作り直したものです。ネイティブの SwiftUI、
浮かぶガラスのパネル、設定は不要です。

## 仕組み

1. どのアプリでも **⌘** を約1秒押し続ける
2. CmdPeek が macOS のアクセシビリティ API で、前面アプリのメニューバーを読み取る
3. ショートカットのあるメニュー項目を、メニューごとにまとめてガラスのパネルに表示
4. ⌘ を離す（または別のキーを押す）と消える

**ショートカットをメニューバーに載せているアプリなら何でも** 動きます。アプリごとの設定やショートカットのデータベースは不要です。

## 主な機能

- 通常の ⌘ ショートカットの邪魔をしない長押し検出
- アプリ自身から読み取るので、一覧は常に最新
- メニュー（ファイル・編集・表示…）ごとに複数列で表示
- ネイティブの **Liquid Glass** デザイン（SwiftUI ＋ `NSPanel`）
- メニューバー常駐のみ。Dock にもウインドウにも出ません

## ビルドとインストール

**必要なもの：** macOS 27 以降、macOS 27 SDK 入りの Xcode

```bash
git clone https://github.com/sonch9501/CmdPeek.git
cd CmdPeek
open CmdPeek.xcodeproj        # Signing の Team を自分のものに設定して Run
```

DMG を作る場合：

```bash
chmod +x scripts/build_dmg.sh
./scripts/build_dmg.sh        # → dist/CmdPeek.dmg
```

> Developer ID での署名を推奨します。ad-hoc 署名だと、再ビルドのたびにアクセシビリティ権限が外れることがあります。

### 初回起動

**システム設定 → プライバシーとセキュリティ → アクセシビリティ** で **CmdPeek** を許可します。
あとは好きなアプリで ⌘ を長押しするだけです。

App Sandbox はあえて無効にしています。他のアプリのメニューを読むにはアクセシビリティ権限が必要で、サンドボックスではそれができないためです。

## ファイル構成

```text
CmdPeek/
├── CmdPeekApp.swift           # エントリポイント、メニューバー常駐
├── HoldDetector.swift         # ⌘ 長押し検出
├── MenuReader.swift           # アクセシビリティ API でメニュー項目を読む
├── ShortcutPanel.swift        # フローティングの NSPanel
└── ShortcutOverlayView.swift  # Liquid Glass の SwiftUI 表示
scripts/build_dmg.sh           # Release ビルド → DMG 作成
```

## ロードマップ

- [ ] 特殊キー（矢印・Tab・Return など）に対応（`AXMenuItemCmdVirtualKey`）
- [ ] パネル内の検索
- [ ] 長押し時間の設定
- [ ] アプリごとの並べ替え・お気に入り

## 既知の制限

- 文字を持たないキー（`AXMenuItemCmdChar` が空：矢印・Tab など）のショートカットはまだ表示されません。
- ⌘ を押したまま別のキーを押すと、パネルは閉じます。
- メニューバーに出ていないショートカットは検出できません。

## コントリビュート

Issue・Pull Request 歓迎です。特に特殊キー対応と検索機能。
メニューを開く手間が減ったら ⭐ をお願いします。
