#!/bin/bash
# App Store screenshots: builds the app, captures each scene on a 6.9" simulator, writes JPEGs to screenshots/raw (App Store Connect rejects PNGs with alpha). Upload as IPHONE_67.
# Usage: scripts/screenshots.sh   (DEVICE="iPhone 17 Pro Max" by default)
set -euo pipefail
cd "$(dirname "$0")/.."

DEVICE="${DEVICE:-iPhone 17 Pro Max}"
OUT=screenshots/raw
UDID=$(xcrun simctl list devices available | grep -m1 "    $DEVICE (" | grep -oE '[0-9A-F-]{36}') || { echo "No simulator named '$DEVICE'"; exit 1; }

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 --dataNetwork wifi
trap 'xcrun simctl status_bar "$UDID" clear; xcrun simctl ui "$UDID" appearance light' EXIT

xcodebuild build -quiet -project CortexTodo.xcodeproj -scheme CortexTodo -configuration Debug \
  -destination "platform=iOS Simulator,id=$UDID" -derivedDataPath .build
APP=.build/Build/Products/Debug-iphonesimulator/CortexTodo.app
BUNDLE_ID=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Info.plist")
xcrun simctl install "$UDID" "$APP"

mkdir -p "$OUT"
shot() { # name appearance launch-args...
  local name=$1 look=$2; shift 2
  xcrun simctl ui "$UDID" appearance "$look"
  xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
  xcrun simctl launch "$UDID" "$BUNDLE_ID" "$@" >/dev/null
  sleep 3
  xcrun simctl io "$UDID" screenshot --type=jpeg "$OUT/$name.jpg" >/dev/null
  echo "$OUT/$name.jpg"
}

shot 01-widgets      light -showcase YES
shot 02-list         light -demo YES
shot 03-widgets-dark dark  -showcase YES
shot 04-list-dark    dark  -demo YES
