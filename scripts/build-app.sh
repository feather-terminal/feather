#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP="$ROOT/Feather.app"

cd "$ROOT"

# Marketing version tracks the nearest `vX.Y.Z` git tag — exactly that string
# on a tagged commit, or `X.Y.Z-N-gHASH` for N commits past it, so a dev build
# is always traceable back to source. CFBundleVersion is the total commit
# count: a plain monotonically increasing integer, per Apple's guidance, that
# never resets across tags.
GIT_DESCRIBE="$(git describe --tags --match 'v*' --always --dirty 2>/dev/null || echo v0.0.0)"
MARKETING_VERSION="${GIT_DESCRIBE#v}"
BUILD_NUMBER="$(git rev-list --count HEAD 2>/dev/null || echo 0)"

swift build -c release --product Feather

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$(swift build -c release --show-bin-path)/Feather" "$APP/Contents/MacOS/Feather"

if [ -f "$ROOT/icon/Feather.icns" ]; then
    cp "$ROOT/icon/Feather.icns" "$APP/Contents/Resources/Feather.icns"
fi

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Feather</string>
    <key>CFBundleDisplayName</key>
    <string>Feather</string>
    <key>CFBundleIdentifier</key>
    <string>com.feather.terminal</string>
    <key>CFBundleExecutable</key>
    <string>Feather</string>
    <key>CFBundleIconFile</key>
    <string>Feather</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$MARKETING_VERSION</string>
    <key>CFBundleVersion</key>
    <string>$BUILD_NUMBER</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

codesign --force --sign - "$APP" >/dev/null 2>&1 || true

echo "Built $APP ($MARKETING_VERSION, build $BUILD_NUMBER)"

if [ "${1:-}" = "--install" ] || [ "${2:-}" = "--install" ]; then
    INSTALLED="/Applications/Feather.app"
    rm -rf "$INSTALLED"
    cp -R "$APP" "$INSTALLED"
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$INSTALLED"
    echo "Installed $INSTALLED"
fi

if [ "${1:-}" = "--open" ]; then
    open "$APP"
fi
