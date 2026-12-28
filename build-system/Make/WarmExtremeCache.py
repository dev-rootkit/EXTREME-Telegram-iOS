"""Populate Bazel's disk cache in a disposable Bitrise checkout."""
import os
from pathlib import Path
import signal
import subprocess
import time


MAX_SECONDS = 50 * 60
MAX_KIB = 11 * 1024 * 1024
CACHE = Path.home() / "extreme-bazel-cache"


def stop_build(process):
    for sig, timeout in [(signal.SIGINT, 45), (signal.SIGTERM, 10), (signal.SIGKILL, 10)]:
        try:
            os.killpg(process.pid, sig)
        except ProcessLookupError:
            return process.wait()
        try:
            return process.wait(timeout)
        except subprocess.TimeoutExpired:
            continue
    raise RuntimeError("Failed to stop the cache warmup")


def main():
    if not os.environ.get("BITRISE_BUILD_URL"):
        raise SystemExit("Run warm-cache in a fresh Bitrise checkout")
    CACHE.mkdir(exist_ok=True)
    deadline = time.monotonic() + MAX_SECONDS
    command = ["bash", "build-system/Make/BuildExtremeUnsigned.sh"]
    process = subprocess.Popen(command, start_new_session=True, env=dict(os.environ, EXTREME_WARMUP="1"))
    try:
        while True:
            try:
                status = process.wait(timeout=min(45, max(0, deadline - time.monotonic())))
                if status:
                    return status
                break
            except subprocess.TimeoutExpired:
                size = int(subprocess.check_output(["du", "-sk", str(CACHE)]).split()[0])
                print(f"Bazel disk cache: {size // 1024} MiB", flush=True)
                if time.monotonic() >= deadline or size >= MAX_KIB:
                    if process.poll() is not None:
                        if process.returncode:
                            return process.returncode
                        break
                    print("Warmup limit reached. Interrupting Bazel before saving cache.", flush=True)
                    stop_build(process)
                    break
    finally:
        if process.poll() is None:
            stop_build(process)
    if not any(path.is_file() for path in (CACHE / "ac").rglob("*")):
        raise SystemExit("No cached Bazel actions found. Check the disk cache configuration.")
    print("Bazel cache ready to upload. This step does not verify the full build.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
