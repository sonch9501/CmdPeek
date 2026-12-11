#!/usr/bin/env bash
# CmdPeek を Release ビルドして DMG を作る。
# 使い方: ./scripts/build_dmg.sh   （CmdPeek ディレクトリで実行）
set -euo pipefail

APP_NAME="CmdPeek"
SCHEME="CmdPeek"
BUILD_DIR="build"
DIST_DIR="dist"

xcodebuild \
  -project "${APP_NAME}.xcodeproj" \
  -scheme "${SCHEME}" \
  -configuration Release \
  -derivedDataPath "${BUILD_DIR}" \
  clean build

APP_PATH="${BUILD_DIR}/Build/Products/Release/${APP_NAME}.app"
DMG_PATH="${DIST_DIR}/${APP_NAME}.dmg"

mkdir -p "${DIST_DIR}"
rm -f "${DMG_PATH}"
hdiutil create -volname "${APP_NAME}" -srcfolder "${APP_PATH}" -ov -format UDZO "${DMG_PATH}"

echo "DMG を作成しました: ${DMG_PATH}"

# 他人に配る場合は公証（Developer ID 署名済みのとき）。事前に
#   xcrun notarytool store-credentials AC_NOTARY ...
# を実行しておき、以下のコメントを外す:
# xcrun notarytool submit "${DMG_PATH}" --keychain-profile AC_NOTARY --wait
# xcrun stapler staple "${DMG_PATH}"
