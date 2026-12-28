"""Select a working iPhone toolchain on a Buildkite macOS image."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys


def report(message):
    print(message, file=sys.stderr, flush=True)


def installed_paths(pin):
    # Include the agent's selection even for bundles outside /Applications.
    selected = subprocess.run(["xcode-select", "-p"], text=True, stdout=subprocess.PIPE)
    if selected.returncode == 0 and selected.stdout.strip():
        yield Path(selected.stdout.strip())
    if shutil.which("xcodes"):
        result = subprocess.run(["xcodes", "installed", pin], stdout=subprocess.PIPE, text=True)
        if result.returncode == 0 and result.stdout.strip().startswith("/"):
            yield Path(result.stdout.strip()) / "Contents/Developer"
    for base in (Path("/Applications"), Path.home() / "Applications"):
        for bundle in sorted(base.glob("Xcode*.app")):
            yield bundle / "Contents/Developer"


def version_tuple(version):
    major, minor, patch = (version.split(".") + ["0", "0"])[:3]
    return int(major), int(minor), int(patch)


def main():
    pin = json.loads(Path("versions.json").read_text())["xcode"]
    required = version_tuple(pin)
    choices = []
    seen = set()
    for developer in installed_paths(pin):
        developer = developer.resolve()
        if developer in seen or not developer.is_dir():
            continue
        seen.add(developer)
        env = dict(os.environ, DEVELOPER_DIR=str(developer))
        result = subprocess.run(["xcodebuild", "-version"], env=env, text=True, stdout=subprocess.PIPE)
        report(f"{developer}: {result.stdout.strip() or 'Xcode version unavailable'}")
        match = re.search(r"^Xcode (\d+(?:\.\d+){0,2})\s*$", result.stdout, re.MULTILINE)
        if result.returncode or not match or "beta" in developer.parent.parent.name.lower():
            continue
        version = version_tuple(match[1])
        if version[0] == required[0] and version >= required:
            choices.append((version, developer))

    for version, developer in sorted(choices):
        env = dict(os.environ, DEVELOPER_DIR=str(developer))
        sdk = subprocess.run(["xcrun", "--sdk", "iphoneos", "--show-sdk-version"],
                             env=env, text=True, stdout=subprocess.PIPE)
        if sdk.returncode or not sdk.stdout.strip():
            report(f"No iPhoneOS SDK at {developer}")
            continue
        if version != required:
            report(f"Warning: Xcode {pin} unavailable, testing with a newer toolchain in the same major release.")
        report(f"Using {developer} with iPhoneOS {sdk.stdout.strip()}")
        print(developer)
        return
    raise SystemExit(f"No usable Xcode {pin} or later {required[0]}.x with an iPhoneOS SDK on this agent.")


if __name__ == "__main__":
    main()
