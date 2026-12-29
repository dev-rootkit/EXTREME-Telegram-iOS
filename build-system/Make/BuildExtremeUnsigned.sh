#!/bin/bash
# CI only: the unsigned build adjusts the disposable checkout of rules_apple.
set -euo pipefail
if [[ "${GITHUB_ACTIONS:-}" != true && -z "${CM_BUILD_ID:-}" && -z "${BITRISE_BUILD_URL:-}" && -z "${BUILDKITE_BUILD_URL:-}" ]]; then
  echo "Run in an isolated GitHub Actions, Buildkite, Bitrise or Codemagic checkout." >&2
  exit 1
fi

BAZEL_USER_ROOT=$(mktemp -d)
BUILD_NUMBER_OFFSET="$(cat build_number_offset)"
COMMIT_COUNT=$(git rev-list --count HEAD)
BUILD_NUMBER=$((COMMIT_COUNT + BUILD_NUMBER_OFFSET))

# Keep the upstream App Store configuration untouched. Bazel derives the
# extension IDs and app group from this build's bundle ID.
EXTREME_ID=com.devrootkit.extreme
CONFIG="$BAZEL_USER_ROOT/extreme.json"
python3 - "$CONFIG" "$EXTREME_ID" <<'PY'
import json
from pathlib import Path
import sys

config = json.loads(Path("build-system/appstore-configuration.json").read_text())
config["bundle_id"] = sys.argv[2]
config["app_specific_url_scheme"] = "extremetg"
# Standalone signing does not provision Telegram's iCloud container.
# Keep the optional CloudKit address lookup and its entitlements off together.
config["enable_icloud"] = False
Path(sys.argv[1]).write_text(json.dumps(config))
PY

# Omit the profile embedding action only in this unsigned CI checkout.
python3 - <<'PY'
from pathlib import Path
rules = Path("build-system/bazel-rules/rules_apple/apple/internal/ios_rules.bzl")
source = rules.read_text()
guard = "if platform_prerequisites.platform.is_device:"
embed = "\n        processor_partials.append(\n            partials.provisioning_profile_partial("
if guard + embed not in source:
    raise SystemExit("Unexpected rules_apple profile embedding implementation")
unsigned_guard = 'if platform_prerequisites.platform.is_device and "extreme_unsigned_ipa" not in ctx.features:'
rules.write_text(source.replace(guard + embed, unsigned_guard + embed))
PY
# Build an unsigned archive for later signing with real device profiles.
printf '\n%s\n' 'build --//Telegram:disableProvisioningProfiles --features=disable_legacy_signing --features=extreme_unsigned_ipa' >> .bazelrc
if [[ -n "${BITRISE_BUILD_URL:-}" ]]; then
  mkdir -p "$HOME/extreme-bazel-cache"
  printf 'build --disk_cache=%s/extreme-bazel-cache\n' "$HOME" >> .bazelrc
fi
# During warmup, let Bazel stop at the first compiler error.
build_args=(build)
if [[ "${EXTREME_WARMUP:-}" != 1 ]]; then
  build_args+=(--continueOnError)
fi
make_args=(--bazelUserRoot="$BAZEL_USER_ROOT")
# The Buildkite selector has already checked the minimum version, major and SDK.
if [[ -n "${BUILDKITE_BUILD_URL:-}" && -n "${DEVELOPER_DIR:-}" ]]; then
  make_args+=(--overrideXcodeVersion)
fi
python3 -u build-system/Make/Make.py \
  "${make_args[@]}" \
  "${build_args[@]}" \
  --configurationPath="$CONFIG" \
  --xcodeManagedCodesigning \
  --configuration=release_arm64 \
  --buildNumber="$BUILD_NUMBER"
# Check the actual Bazel setting before publishing a re-signable IPA.
if ! grep -Fxq 'telegram_enable_icloud = False' build-input/configuration-repository/variables.bzl; then
  echo "Expected CloudKit to be disabled for standalone EXTREME" >&2
  exit 1
fi
test -s bazel-bin/Telegram/Telegram.ipa
unzip -tq bazel-bin/Telegram/Telegram.ipa
python3 - "$EXTREME_ID" <<'PY'
import plistlib
import re
import sys
import zipfile

expected = sys.argv[1]
with zipfile.ZipFile("bazel-bin/Telegram/Telegram.ipa") as ipa:
    names = ipa.namelist()
    if any(n.endswith("/embedded.mobileprovision") for n in names):
        raise SystemExit("Unexpected embedded provisioning profile")
    apps = [n for n in names if re.fullmatch(r"Payload/[^/]+\.app/Info\.plist", n)]
    if len(apps) != 1:
        raise SystemExit("Expected one top-level app")
    info = plistlib.loads(ipa.read(apps[0]))
    if info.get("CFBundleIdentifier") != expected or info.get("CFBundleDisplayName") != "EXTREME":
        raise SystemExit("Unexpected EXTREME app identifier or display name")
    schemes = [scheme for item in info.get("CFBundleURLTypes", []) for scheme in item.get("CFBundleURLSchemes", [])]
    if schemes != ["extremetg"]:
        raise SystemExit(f"Unexpected URL schemes: {schemes}")
    executable = info.get("CFBundleExecutable", "")
    binary = apps[0].rsplit("/", 1)[0] + "/" + executable
    if not executable or "/" in executable or binary not in names or ipa.getinfo(binary).file_size == 0:
        raise SystemExit("Missing or empty EXTREME executable")
    seen = {expected}
    for path in names:
        if path.endswith((".appex/Info.plist", ".app/Info.plist")) and path != apps[0]:
            identifier = plistlib.loads(ipa.read(path)).get("CFBundleIdentifier", "")
            if not identifier.startswith(expected + ".") or identifier in seen:
                raise SystemExit(f"Invalid or duplicate bundle identifier in {path}: {identifier}")
            seen.add(identifier)
    print("Verified bundle IDs:", sorted(seen))
PY
mkdir -p build-artifacts
cp bazel-bin/Telegram/Telegram.ipa build-artifacts/EXTREME.ipa
