#!/bin/sh
set -eu
cd "$(dirname "$0")"
APP="build/Mouse Scroll Reverser.app"
mkdir -p "$APP/Contents/MacOS"
cp Info.plist "$APP/Contents/Info.plist"
swiftc -O -swift-version 5 -target "$(uname -m)-apple-macosx12.0" Sources/*.swift -o "$APP/Contents/MacOS/MouseScrollReverser"
codesign --force --sign - "$APP"
echo "Built: $PWD/$APP"
