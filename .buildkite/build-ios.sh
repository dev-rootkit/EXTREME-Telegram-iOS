#!/bin/bash
set -euo pipefail
: "${BUILDKITE_BUILD_URL:?Run on a disposable Buildkite macOS agent}"

echo "--- Find Xcode and verify the iPhoneOS SDK"
sw_vers
test "$(uname -m)" = arm64
df -h .
DEVELOPER_DIR=$(python3 .buildkite/select-xcode.py)
export DEVELOPER_DIR
xcode-select -p
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version

echo "--- Check launch sources and standalone storage selection"
ui=submodules/TelegramUI/Sources
profiles=submodules/TelegramUI/Components/PeerInfo
common="$profiles/PeerInfoCommon/Sources"
xcrun swiftc -frontend -parse "$ui/AppDelegate.swift" "$ui/SceneDelegate.swift" \
  "$ui/ExtremePanelController.swift" "$ui/ExtremeHub.swift" "$ui/TelegramRootController.swift" \
  "$ui/ExtremeChatBackdrop.swift" "$ui/ExtremeTestMode.swift" \
  "$common"/Extreme*.swift \
  "$profiles/PeerInfoScreen/Sources/PeerInfoSettingsItems.swift" \
  "$profiles/ProfileScreen/Sources/Actions/ProfileHeaderTapHandler.swift" \
  "$profiles/ProfileScreen/Sources/PageCore/ProfilePageCore+Layout.swift" \
  "$profiles/PeerInfoPanes/Sources/PeerInfoPaneContainerNode.swift" \
  "$profiles/PeerInfoVisualMediaPaneNode/Sources/GiftsListView.swift" \
  "$profiles/PeerInfoVisualMediaPaneNode/Sources/LocalProfileGifts.swift" \
  "$profiles/PeerInfoData/Sources/PeerInfoData.swift" \
  "submodules/TelegramUI/Components/Gifts/GiftViewScreen/Sources/GiftViewScreen.swift" \
  "submodules/TelegramUI/Components/Gifts/GiftStoreScreen/Sources/GiftStoreScreen.swift" \
  "submodules/TelegramUI/Components/Gifts/GiftStoreScreen/Sources/BalanceComponent.swift" \
  "submodules/TelegramUI/Components/Gifts/GiftOptionsScreen/Sources/GiftOptionsScreen.swift" \
  "submodules/TelegramUI/Components/Wallet/PeerWalletScreen/Sources/PeerWalletScreen.swift" \
  "submodules/TelegramUI/Components/Wallet/WalletScreen/Sources/WalletScreen.swift" \
  "submodules/TelegramUI/Components/Stars/StarsTransactionsScreen/Sources/StarsTransactionsScreen.swift" \
  "submodules/TelegramUI/Components/Settings/CollectibleItemInfoScreen/Sources/CollectibleItemInfoScreen.swift" \
  "$profiles/PeerInfoScreen/Sources/PeerInfoHeaderNode.swift" \
  "$profiles/ProfileScreen/Sources/ProfileSnapshotAdapter.swift" \
  "$profiles/ProfileScreen/Sources/ProfileScreen.swift" \
  "$profiles/ProfileScreen/Sources/PageCore/ProfilePageCore+Pass.swift" \
  "$profiles/PeerInfoCoverComponent/Sources/PeerInfoGiftsCoverComponent.swift" \
  "$profiles/PeerInfoScreen/Sources/PeerInfoProfileItems.swift" \
  "$profiles/PeerInfoScreen/Sources/ListItems/ExtremeShelfItem.swift" \
  "$profiles/ProfileScreen/Sources/ExtremeShelfContent.swift" "$profiles/ProfileScreen/Sources/ProfileScreenComponent.swift" \
  submodules/TabBarUI/Sources/TabBarController.swift submodules/TabBarUI/Sources/TabBarContollerNode.swift \
  submodules/TelegramUI/Components/TabBarComponent/Sources/TabBarComponent.swift \
  submodules/TelegramUI/Components/Chat/ChatMessageTextBubbleContentNode/Sources/ChatMessageTextBubbleContentNode.swift \
  Telegram/NotificationService/Sources/NotificationService.swift \
  submodules/TelegramUI/Components/Chat/ChatTextInputPanelNode/Sources/InputIconButtonComponent.swift \
  "$ui/ChatControllerNode.swift" "$ui/ChatController.swift" "$ui/Chat/ChatControllerLoadDisplayNode.swift" \
  submodules/PasscodeCore/Sources/Passcode.swift
storage_test=$(mktemp -d)
xcrun swiftc "$ui/ExtremeAppStorage.swift" .buildkite/CheckAppStorage.swift -o "$storage_test/check"
"$storage_test/check"
xcrun swiftc -swift-version 5 "$ui/ExtremeTestMode.swift" "$common/ExtremeLocalProfile.swift" \
  .buildkite/CheckExtremePreferences.swift -o "$storage_test/preferences"
"$storage_test/preferences"

echo "--- Type-check the standalone EXTREME panel with the iPhone SDK"
ios_sdk=$(xcrun --sdk iphoneos --show-sdk-path)
find submodules/EXTREME/Sources/EXTREME -name '*.swift' -type f > "$storage_test/sources"
xcrun --sdk iphoneos swiftc -sdk "$ios_sdk" -target arm64-apple-ios15.0 -swift-version 5 \
  -emit-module -module-name EXTREME -emit-module-path "$storage_test/EXTREME.swiftmodule" \
  @"$storage_test/sources"
xcrun --sdk iphoneos swiftc -sdk "$ios_sdk" -target arm64-apple-ios15.0 -swift-version 5 \
  -warnings-as-errors -emit-module -module-name PeerInfoCommon -emit-module-path "$storage_test/PeerInfoCommon.swiftmodule" \
  "$common/ExtremeLocalProfile.swift"
xcrun --sdk iphoneos swiftc -sdk "$ios_sdk" -target arm64-apple-ios15.0 -swift-version 5 \
  -warnings-as-errors -typecheck -I "$storage_test" "$ui/ExtremePanelController.swift" "$ui/ExtremeHub.swift" \
  "$ui/ExtremeTestMode.swift" "$ui/ExtremeChatBackdrop.swift"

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
cp .buildkite/EXTREMELocalTestTests.swift "$integrated/Tests/EXTREMETests/"
python3 .buildkite/test-with-keychain.py "$integrated"

echo "--- Fetch history and pinned submodules"
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  git fetch --unshallow origin
fi
git submodule update --init --recursive --jobs 4

echo "--- Build and verify the unsigned Telegram IPA"
bash build-system/Make/BuildExtremeUnsigned.sh
test -s build-artifacts/EXTREME.ipa
