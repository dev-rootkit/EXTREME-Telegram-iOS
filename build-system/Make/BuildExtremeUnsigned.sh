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
  --configurationPath="build-system/appstore-configuration.json" \
  --codesigningInformationPath=build-system/fake-codesigning \
  --configuration=release_arm64 \
  --buildNumber="$BUILD_NUMBER"
test -s bazel-bin/Telegram/Telegram.ipa
unzip -tq bazel-bin/Telegram/Telegram.ipa
if unzip -Z1 bazel-bin/Telegram/Telegram.ipa | grep -E '/embedded\.mobileprovision$'; then
  echo "Unexpected embedded provisioning profile in unsigned archive" >&2
  exit 1
fi
mkdir -p build-artifacts
cp bazel-bin/Telegram/Telegram.ipa build-artifacts/EXTREME.ipa
