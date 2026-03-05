#!/bin/bash
set -e

APP_NAME="快速汇率"
BUNDLE_DIR="$APP_NAME.app"
CONTENTS="$BUNDLE_DIR/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

# Build release
swift build -c release --product FastExchange

# Create .app bundle structure
rm -rf "$BUNDLE_DIR"
mkdir -p "$MACOS"
mkdir -p "$RESOURCES"

# Copy executable
cp .build/release/FastExchange "$MACOS/FastExchange"

# Copy Info.plist
cp Sources/FastExchangeApp/Info.plist "$CONTENTS/Info.plist"

echo "✅ Built: $BUNDLE_DIR"
echo "   Run: open \"$BUNDLE_DIR\""
