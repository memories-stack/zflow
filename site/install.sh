#!/bin/bash
# ZFlow — 1-Line Clean macOS Installer (Apple Silicon + Intel Universal, Zero Gatekeeper Prompt)
set -euo pipefail

echo "=========================================="
echo "  ZFlow — Nikon 10-bit Slow-Motion Studio"
echo "=========================================="

MANIFEST_URL="https://memories-stack.github.io/zflow/update.json?t=$(date +%s)"
echo "[1/4] Checking latest release..."
JSON=$(curl -fsSL "$MANIFEST_URL")
DMG_URL=$(python3 -c 'import sys,json; print(json.loads(sys.stdin.read())["dmg_url"])' <<< "$JSON")
VER=$(python3 -c 'import sys,json; print(json.loads(sys.stdin.read())["version"])' <<< "$JSON")

TMP_DMG="/tmp/ZFlow-v${VER}-install.dmg"
MNT_DIR="/tmp/zflow_mnt_$$"

echo "[2/4] Downloading ZFlow v${VER}..."
curl -fL --progress-bar "$DMG_URL" -o "$TMP_DMG"

echo "[3/4] Installing to /Applications/ZFlow.app..."
killall ZFlow 2>/dev/null || true
pkill -f "ZFlow.app/Contents/Resources/server.py" 2>/dev/null || true
sleep 0.3

mkdir -p "$MNT_DIR"
hdiutil attach "$TMP_DMG" -nobrowse -quiet -mountpoint "$MNT_DIR"
rm -rf /Applications/ZFlow.app
cp -R "$MNT_DIR/ZFlow.app" /Applications/ZFlow.app
hdiutil detach "$MNT_DIR" -quiet || true
rmdir "$MNT_DIR" 2>/dev/null || true
rm -f "$TMP_DMG"

echo "[4/4] Clearing quarantine & launching ZFlow..."
xattr -cr /Applications/ZFlow.app 2>/dev/null || true
open /Applications/ZFlow.app

echo "DONE! ZFlow v${VER} is installed and ready in /Applications/ZFlow.app"
