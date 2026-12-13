#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

swift build -c release
build_dir=$(swift build -c release --show-bin-path)
app=".build/Imperialism II SGEditor.app"
resource_bundle="$build_dir/Imperialism2SGEditor_Imperialism2SGEditor.bundle"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$build_dir/Imperialism2SGEditor" "$app/Contents/MacOS/Imperialism2SGEditor"
if [ -d "$resource_bundle" ]; then
  cp -R "$resource_bundle" "$app/"
else
  echo "SwiftPM resource bundle not found: $resource_bundle" >&2
  exit 1
fi
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>Imperialism2SGEditor</string>
    <key>CFBundleIdentifier</key><string>org.nickshanks.imperialism2sgeditor</string>
    <key>CFBundleName</key><string>Imperialism II SGEditor</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST
printf 'Built %s\n' "$app"
