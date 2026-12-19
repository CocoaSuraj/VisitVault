#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

device_id=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = [d for group in json.load(sys.stdin)["devices"].values() for d in group
           if d.get("isAvailable") and d["name"].startswith("iPhone")]
devices.sort(key=lambda d: d["state"] != "Booted")
if not devices:
    sys.exit("Install an iPhone simulator runtime in Xcode first.")
print(devices[0]["udid"])
')

xcrun simctl boot "$device_id" 2>/dev/null || true
xcrun simctl bootstatus "$device_id" -b
open -a Simulator
build_dir="$PWD/.build"
xcodebuild -project VisitVault.xcodeproj -scheme VisitVault \
    -destination "platform=iOS Simulator,id=$device_id" \
    -derivedDataPath "$build_dir" build
app_path="$build_dir/Build/Products/Debug-iphonesimulator/VisitVault.app"
bundle_id=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app_path/Info.plist")
xcrun simctl install "$device_id" "$app_path"
xcrun simctl launch "$device_id" "$bundle_id"
