"""Run SwiftPM tests with a temporary file-based keychain on a disposable Mac."""
from contextlib import ExitStack
import os
from pathlib import Path
import secrets
import shlex
import subprocess
import sys
import tempfile


def security(command, *args):
    # Avoid including the temporary password in an exception or build log.
    result = subprocess.run(["security", command, *args])
    if result.returncode:
        raise SystemExit(f"security {command} failed ({result.returncode})")


def main(package):
    if not os.environ.get("BUILDKITE_BUILD_URL"):
        raise SystemExit("Expected an isolated Buildkite macOS agent")
    # A headless agent may have no default keychain yet.
    old = subprocess.run(["security", "default-keychain", "-d", "user"],
                         capture_output=True, text=True)
    previous = shlex.split(old.stdout) if old.returncode == 0 else []
    search = shlex.split(subprocess.check_output(
        ["security", "list-keychains", "-d", "user"], text=True
    ))

    with tempfile.TemporaryDirectory() as directory, ExitStack() as cleanup:
        keychain = str(Path(directory) / "EXTREME-tests.keychain-db")
        password = secrets.token_hex(32)
        security("create-keychain", "-p", password, keychain)
        cleanup.callback(security, "delete-keychain", keychain)
        cleanup.callback(security, "default-keychain", "-d", "user", "-s", *previous)
        cleanup.callback(security, "list-keychains", "-d", "user", "-s", *search)
        security("list-keychains", "-d", "user", "-s", keychain)
        security("default-keychain", "-d", "user", "-s", keychain)
        security("unlock-keychain", "-p", password, keychain)

        # Report OSStatus before starting the suite, which maps errors to operationUnavailable.
        subprocess.run(["swift", ".buildkite/check-keychain.swift"], check=True)
        return subprocess.run(["swift", "test", "--package-path", package]).returncode


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
