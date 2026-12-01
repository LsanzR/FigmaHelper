#!/bin/zsh
# Builds a release binary and wraps it in FigmaHelper.app (double-clickable).
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release
BIN="$(swift build -c release --show-bin-path)/FigmaHelper"

APP="build/FigmaHelper.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/FigmaHelper"
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"   # regenerate with: python3 Assets/make-icon.py

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Figma Helper</string>
  <key>CFBundleDisplayName</key><string>Figma Helper</string>
  <key>CFBundleIdentifier</key><string>local.figmahelper</string>
  <key>CFBundleExecutable</key><string>FigmaHelper</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

# Sign with a stable identity. Keychain access is granted to the app's designated requirement:
# an ad-hoc signature (`--sign -`) is just the binary's hash, which changes on every build, so
# macOS would ask for the login password again after each rebuild. An Apple Development
# certificate gives a requirement (bundle id + team) that survives rebuilds.
# Override with: SIGN_IDENTITY="<name or SHA-1>" ./build-app.sh
IDENTITY="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')}"
if [[ -n "$IDENTITY" ]]; then
  codesign --force --sign "$IDENTITY" "$APP"
else
  echo "warning: no Apple Development certificate found; signing ad-hoc (Keychain will ask again after each build)" >&2
  codesign --force --sign - "$APP"
fi
echo "Built $PWD/$APP"
