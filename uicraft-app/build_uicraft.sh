#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/uicraft-app/Sources/main.swift"
PACKS="$ROOT/icon-packs"
VERSION="${UICRAFT_VERSION:-1.6.4}"
BUILD_TMP="${BUILD_TMP:-$ROOT/.build/uicraft}"
MODE="install"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dist)
      MODE="dist"
      shift
      ;;
    --release)
      MODE="release"
      if [[ $# -ge 2 && "$2" != -* ]]; then
        VERSION="$2"
        shift 2
      else
        shift
      fi
      ;;
    *)
      echo "Unknown option: $1 (supported: --dist, --release [version])" >&2
      exit 1
      ;;
  esac
done

mkdir -p "$BUILD_TMP"
if [[ "$MODE" == "install" ]]; then
  APP_BUNDLE="/Applications/UICraft.app"
else
  DIST_DIR="$BUILD_TMP/dist"
  mkdir -p "$DIST_DIR"
  APP_BUNDLE="$DIST_DIR/UICraft.app"
fi

echo "[1/4] Compiling universal macOS binary (arm64 + x86_64, minos 13.0)..."
swiftc -O -target arm64-apple-macos13.0 -parse-as-library \
  -framework SwiftUI -framework AppKit -framework UniformTypeIdentifiers \
  "$SRC" -o "$BUILD_TMP/UICraft-arm64"

swiftc -O -target x86_64-apple-macos13.0 -parse-as-library \
  -framework SwiftUI -framework AppKit -framework UniformTypeIdentifiers \
  "$SRC" -o "$BUILD_TMP/UICraft-x86_64"

lipo -create -output "$BUILD_TMP/UICraft" "$BUILD_TMP/UICraft-arm64" "$BUILD_TMP/UICraft-x86_64"

echo "[2/4] Assembling $APP_BUNDLE ..."
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources/icon-packs"
cp "$BUILD_TMP/UICraft" "$APP_BUNDLE/Contents/MacOS/UICraft"
chmod +x "$APP_BUNDLE/Contents/MacOS/UICraft"

cp "$PACKS/flat-kawaii/icns/uicraft.icns" "$APP_BUNDLE/Contents/Resources/UICraft.icns"
cp "$PACKS/manifest.json" "$APP_BUNDLE/Contents/Resources/icon-packs/"

# Dynamically embed all icon packs containing png/ and icns/
for pack_dir in "$PACKS"/*/; do
  [[ -d "$pack_dir/png" ]] || continue
  pack_name="$(basename "$pack_dir")"
  mkdir -p "$APP_BUNDLE/Contents/Resources/icon-packs/$pack_name/png"
  cp "$pack_dir/png/"*.png "$APP_BUNDLE/Contents/Resources/icon-packs/$pack_name/png/"
  if [[ -d "$pack_dir/icns" ]] && compgen -G "$pack_dir/icns/*.icns" >/dev/null; then
    mkdir -p "$APP_BUNDLE/Contents/Resources/icon-packs/$pack_name/icns"
    cp "$pack_dir/icns/"*.icns "$APP_BUNDLE/Contents/Resources/icon-packs/$pack_name/icns/"
  fi
done

cat > "$APP_BUNDLE/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleLocalizations</key>
  <array>
    <string>en</string>
    <string>zh-Hans</string>
    <string>zh-Hant</string>
    <string>ja</string>
    <string>ko</string>
  </array>
  <key>CFBundleDisplayName</key>
  <string>UICraft</string>
  <key>CFBundleName</key>
  <string>UICraft</string>
  <key>CFBundleExecutable</key>
  <string>UICraft</string>
  <key>CFBundleIdentifier</key>
  <string>io.github.mofinnear.uicraft</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>${VERSION}</string>
  <key>CFBundleVersion</key>
  <string>${VERSION}</string>
  <key>CFBundleIconFile</key>
  <string>UICraft</string>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.utilities</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSHumanReadableCopyright</key>
  <string>MIT License — UICraft Contributors</string>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

plutil -lint "$APP_BUNDLE/Contents/Info.plist"

echo "[3/4] Ad-hoc signing & verifying..."
xattr -cr "$APP_BUNDLE" 2>/dev/null || true
codesign --force --deep --sign - "$APP_BUNDLE"
codesign --verify --deep --strict "$APP_BUNDLE"
CS_INFO="$(codesign -dvv "$APP_BUNDLE" 2>&1)"
grep -q "Identifier=io.github.mofinnear.uicraft" <<< "$CS_INFO"
grep -q "Info.plist entries=" <<< "$CS_INFO"

echo "[4/4] Running CLI regression tests..."
"$APP_BUNDLE/Contents/MacOS/UICraft" --version
"$APP_BUNDLE/Contents/MacOS/UICraft" --list-packs
"$APP_BUNDLE/Contents/MacOS/UICraft" --self-test
if "$APP_BUNDLE/Contents/MacOS/UICraft" --unknown-flag >/dev/null 2>&1; then
  echo "FAIL: --unknown-flag should exit nonzero" >&2
  exit 1
fi
file "$APP_BUNDLE/Contents/MacOS/UICraft"

if [[ "$MODE" == "release" ]]; then
  DMG_NAME="uicraft-${VERSION}-macos-universal.dmg"
  DMG_STAGE="$BUILD_TMP/dmg-stage"
  mkdir -p "$DMG_STAGE"
  cp -R "$APP_BUNDLE" "$DMG_STAGE/"
  ln -sfn /Applications "$DMG_STAGE/Applications"
  hdiutil create -volname "UICraft ${VERSION}" -srcfolder "$DMG_STAGE" -ov -format UDZO "$DIST_DIR/$DMG_NAME"
  (cd "$DIST_DIR" && shasum -a 256 "$DMG_NAME" > SHA256SUMS.txt)
  echo "[RELEASE] Created $DIST_DIR/$DMG_NAME"
  cat "$DIST_DIR/SHA256SUMS.txt"
fi
echo "[DONE] $APP_BUNDLE"
