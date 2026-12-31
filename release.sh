#!/bin/zsh
# Builds, notarizes and publishes a GitHub release for the version set in build.sh.
# First raise both version numbers in build.sh, then commit and push.
# Needs a Developer ID certificate and a notarytool keychain profile (NOTARY_PROFILE).
set -euo pipefail
cd "${0:A:h}"
PROFILE="${NOTARY_PROFILE:-menuApp-notary}"

[[ -z "$(git status --porcelain)" ]] || { echo "Commit your changes first"; exit 1; }
git fetch -q origin
[[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || { echo "Push main first"; exit 1; }

./build.sh
APP="build/LargeType.app"
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP/Contents/Info.plist")
TAG="v$VERSION"
if gh release view "$TAG" >/dev/null 2>&1; then echo "$TAG already exists; raise the version in build.sh"; exit 1; fi

ditto -c -k --keepParent "$APP" build/notarize.zip
xcrun notarytool submit build/notarize.zip --keychain-profile "$PROFILE" --wait | tee build/notary.log
grep -q "status: Accepted" build/notary.log || { echo "Notarization failed"; exit 1; }
xcrun stapler staple "$APP"
spctl --assess --type execute -vv "$APP"

ZIP="build/LargeType-$VERSION.zip"
ditto -c -k --keepParent "$APP" "$ZIP"
gh release create "$TAG" "$ZIP" --target "$(git rev-parse HEAD)" --title "LargeType $VERSION" \
  --notes "Signed and notarized. Apple silicon, macOS 14 or later. Unzip, move LargeType to Applications, open it, then allow it under System Settings → Privacy & Security → Accessibility."
