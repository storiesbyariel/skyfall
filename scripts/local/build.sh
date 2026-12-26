#!/bin/bash
# Local compatibility build for the Swift 6.3 command line tools and macOS 26 SDK.
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
cd "$script_dir/../.."
root=$PWD
bash "$script_dir/sign.sh" --check
release=${SKYFALL_RELEASE_CONTENTS:-/Applications/Skyfall.app/Contents}
if [[ -z "${SKYFALL_RELEASE_CONTENTS:-}" && ! -d "$release" ]]; then
    release="$(cd "$script_dir/../../.." && pwd)/runtime-0.3.1/Contents"
fi
export SKYFALL_RELEASE_CONTENTS="$release"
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
bash "$root/scripts/local/package.sh" "$stage/.build/arm64-apple-macosx/debug" "$stage/SkyfallLocal.app"
