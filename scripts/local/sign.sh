#!/bin/bash
# Resolve the public certificate fingerprint from local Git config only.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
key=$(/usr/bin/git -C "$root" config --local --get skyfall.appleDevelopmentIdentity || true)
if [[ ! "$key" =~ ^[A-F0-9]{40}$ ]]; then
    echo "Set skyfall.appleDevelopmentIdentity to the uppercase Apple Development SHA-1 fingerprint in local Git config." >&2
    exit 1
fi
if ! /usr/bin/security find-identity -v -p codesigning | /usr/bin/awk -v key="$key" '
    $2 == key && /"Apple Development: / { found++ }
    END { exit found != 1 }'; then
    echo "The configured Apple Development identity is unavailable. Check the login keychain and certificate validity. No ad hoc fallback." >&2
    exit 1
fi
if [[ ${1:-} == --check ]]; then exit 0; fi
app=${1:?Pass a staged Skyfall Local application}
id=com.storiesbyariel.skyfall.local
test "$(/usr/bin/plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")" = "$id"
test "$(/usr/bin/plutil -extract CFBundleExecutable raw "$app/Contents/Info.plist")" = SkyfallLocal
for lib in "$app"/Contents/Frameworks/*.dylib; do
    /usr/bin/codesign --force --sign "$key" --timestamp=none "$lib"
done
/usr/bin/codesign --force --sign "$key" --timestamp=none "$app"
requirement="identifier \"$id\" and anchor apple generic and certificate leaf = H\"$key\""
/usr/bin/codesign --verify --strict --deep -R="$requirement" "$app"
/usr/bin/codesign -d -r- "$app"
