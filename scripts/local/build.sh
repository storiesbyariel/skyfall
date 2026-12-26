#!/bin/bash
# Local compatibility build for the Swift 6.3 command line tools and macOS 26 SDK.
set -euo pipefail
cd "$(dirname "$0")/../.."
root=$PWD
release=/Applications/Skyfall.app/Contents
test "$(plutil -extract CFBundleShortVersionString raw "$release/Info.plist")" = 0.3.1
mkdir -p build
stage=$(mktemp -d "$root/build/local.XXXXXX")
cp scripts/local/Package.swift "$stage/"
mkdir "$stage/Sources"
for name in CSherpaOnnx SkyfallApp SkyfallCore SkyfallL10n SkyfallLiteRT SkyfallOnboarding SkyfallSession SkyfallVoice; do
    cp -R "swift/Sources/$name" "$stage/Sources/"
done
cp scripts/local/AnalyzerInputConverter.swift "$stage/Sources/SkyfallVoice/"
cd "$stage"
python3 "$root/scripts/local/prepare.py"
swift build --triple arm64-apple-macosx26.0 --product SkyfallApp
bash "$root/scripts/local/package.sh" "$stage/.build/arm64-apple-macosx/debug" "$stage/Skyfall Local.app"
