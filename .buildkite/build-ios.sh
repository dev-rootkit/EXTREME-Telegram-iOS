#!/bin/bash
set -euo pipefail
: "${BUILDKITE_BUILD_URL:?Run on a disposable Buildkite macOS agent}"

echo "--- Select the Xcode version pinned in versions.json"
sw_vers
test "$(uname -m)" = arm64
df -h .
version=$(python3 -c 'import json; print(json.load(open("versions.json"))["xcode"])')
# Image updates can change both the default Xcode and the app bundle name.
for app in /Applications/Xcode*.app; do
  developer="$app/Contents/Developer"
  [[ -x "$developer/usr/bin/xcodebuild" ]] || continue
  if DEVELOPER_DIR="$developer" xcodebuild -version | grep -Fxq "Xcode $version"; then
    export DEVELOPER_DIR="$developer"
    break
  fi
done
if ! xcodebuild -version | grep -Fx "Xcode $version"; then
  echo "Xcode $version unavailable on this image. Check the macos-27-medium base image." >&2
  exit 1
fi
xcode-select -p
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version

echo "--- Verify Metal with a Telegram shader"
if ! xcrun metal --version; then
  xcodebuild -downloadComponent MetalToolchain
  xcrun --kill-cache
fi
xcrun metal --version
probe=$(mktemp -d)
xcrun metal -c -target air64-apple-ios15.0 -ffast-math -o "$probe/storyBlob.air" \
  submodules/TelegramUI/Components/Stories/StoryPeerListComponent/MetalResources/storyBlob.metal
xcrun metallib "$probe/storyBlob.air" -o "$probe/storyBlob.metallib"
test -s "$probe/storyBlob.metallib"

echo "--- Test the integrated EXTREME sources"
package=$(mktemp -d)
git -C "$package" init -q
git -C "$package" fetch --depth 1 https://github.com/dev-rootkit/build_2026012024_7373684901.git 05fdcb06cef296dd444e994395702fb89159e3f9
git -C "$package" checkout --detach FETCH_HEAD
integrated=$(mktemp -d)
cp -R "$package/Package.swift" "$package/Tests" submodules/EXTREME/Sources "$integrated/"
swift test --package-path "$integrated"

echo "--- Fetch history and pinned submodules"
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  git fetch --unshallow origin
fi
git submodule update --init --recursive --jobs 4

echo "--- Build and verify the unsigned Telegram IPA"
bash build-system/Make/BuildExtremeUnsigned.sh
test -s build-artifacts/EXTREME.ipa
