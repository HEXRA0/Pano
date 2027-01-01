#!/bin/bash
set -e

echo "🔨 Building Pano (Release)..."
cd "$(dirname "$0")/.."
swift build -c release

APP_NAME="Pano"
BUILD_DIR=".build/release"
APP_DIR="$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "📦 Packaging $APP_NAME.app..."
rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

cp "$BUILD_DIR/$APP_NAME" "$MACOS_DIR/"

cat << 'EOF' > "$CONTENTS_DIR/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>Pano</string>
    <key>CFBundleIdentifier</key>
    <string>com.halil.pano</string>
    <key>CFBundleName</key>
    <string>Pano</string>
    <key>CFBundleDisplayName</key>
    <string>Pano</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
    <key>NSAppleEventsUsageDescription</key>
    <string>Pano seçilen öğeleri otomatik olarak uygulamalara yapıştırmak için izin gerektirir.</string>
</dict>
</plist>
EOF

chmod +x "$MACOS_DIR/$APP_NAME"

echo "🔏 Code signing app bundle..."
codesign --force --deep -s - "$APP_DIR"
echo "✅ Successfully built and packaged $APP_NAME.app!"
