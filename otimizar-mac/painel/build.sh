#!/bin/bash
# Compila o painel em ~/Applications. Precisa do Xcode (swiftc).
set -eu
DIR="$(cd "$(dirname "$0")" && pwd -P)"
APP="${1:-$HOME/Applications/Painel Otimização.app}"
mkdir -p "$APP/Contents/MacOS"
swiftc -O -swift-version 5 "$DIR/main.swift" -o "$APP/Contents/MacOS/painel"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.otimizacao.painel</string>
<key>CFBundleName</key><string>Painel Otimização</string>
<key>CFBundleExecutable</key><string>painel</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSUIElement</key><true/>
<key>Repo</key><string>$(dirname "$DIR")</string>
</dict></plist>
PLIST
codesign --force --sign - "$APP" 2>/dev/null
echo "$APP"
