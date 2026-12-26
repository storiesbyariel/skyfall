#!/bin/bash
# Package only local code and the four pinned release runtimes.
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
bash "$script_dir/sign.sh" --check
bin=$1
app=$2
test ! -e "$app"
release=${SKYFALL_RELEASE_CONTENTS:-/Applications/Skyfall.app/Contents}
if [[ -z "${SKYFALL_RELEASE_CONTENTS:-}" && ! -d "$release" ]]; then
    release="$(cd "$(dirname "$0")/../../.." && pwd)/runtime-0.3.1/Contents"
fi
(
cd "$release/Frameworks"
shasum -a 256 -c <<'HASHES'
254a0c2c493f0d46816fb638eed118e9abb615a3ea118b6603cc6eedd2a037ac  libLiteRtDispatch_AppleCoreAI.dylib
27019a9aae6a5d1ae0fcdaadd8e06c2fb247d2c0de1e0d7a040d8e4e87db1abc  liblitert-lm.dylib
4b25366869fc0a3bfb61a152dc86d21ca43f11333fdd37253ebbe008310de852  libonnxruntime.dylib
316f2d152847a24ad758c101893223c9ad374d45ce8297be90913f0171f89af2  libsherpa-onnx-c-api.dylib
HASHES
)
out="$app/Contents"
mkdir -p "$out"/{MacOS,Frameworks,Resources}
cp "$bin/SkyfallApp" "$out/MacOS/SkyfallLocal"
cp "$release"/{Info.plist,PkgInfo} "$out/"
plutil -replace CFBundleIdentifier -string 'com.storiesbyariel.skyfall.local' "$out/Info.plist"
plutil -replace CFBundleExecutable -string 'SkyfallLocal' "$out/Info.plist"
plutil -replace CFBundleDisplayName -string 'Skyfall Local' "$out/Info.plist"
plutil -replace CFBundleName -string 'Skyfall Local' "$out/Info.plist"
plutil -replace SkyfallBuildConfiguration -string local "$out/Info.plist"
cp "$release/Frameworks"/{libLiteRtDispatch_AppleCoreAI,liblitert-lm,libonnxruntime,libsherpa-onnx-c-api}.dylib "$out/Frameworks/"
cp -R "$release/Resources"/{AppIcon.icns,en.lproj,zh-Hans.lproj,models.lock,keymap.json} "$out/Resources/"
cp -R "$bin"/skyfall_{SkyfallL10n,SkyfallOnboarding}.bundle "$out/Resources/"
bash "$script_dir/sign.sh" "$app"
echo "$app"
