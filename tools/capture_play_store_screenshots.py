"""Capture Play Store screenshots from a running Android emulator."""
from __future__ import annotations

import subprocess
import time
from pathlib import Path

ADB = Path.home() / "AppData/Local/Android/Sdk/platform-tools/adb.exe"
PACKAGE = "com.taqwaacademy.app"
ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "docs" / "google-play" / "store-assets"
PHONE = ASSETS / "phone"
TABLET7 = ASSETS / "tablet-7"
TABLET10 = ASSETS / "tablet-10"


def run(*args: str, check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        [str(ADB), *args],
        check=check,
        capture_output=True,
        text=True,
    )


def wait_for_boot(timeout_s: int = 180) -> None:
    deadline = time.time() + timeout_s
    while time.time() < deadline:
        devices = run("devices").stdout
        if "emulator-" not in devices or "offline" in devices:
            time.sleep(2)
            continue
        boot = run("shell", "getprop", "sys.boot_completed", check=False).stdout.strip()
        if boot == "1":
            return
        time.sleep(2)
    raise TimeoutError("Emulator did not boot in time")


def screenshot(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    raw = subprocess.check_output([str(ADB), "exec-out", "screencap", "-p"])
    path.write_bytes(raw)
    print(f"saved {path.name} ({len(raw)} bytes)")


def tap(x: int, y: int) -> None:
    run("shell", "input", "tap", str(x), str(y))
    time.sleep(2.5)


def main() -> None:
    wait_for_boot()
    apk = ROOT / "build" / "app" / "outputs" / "flutter-apk" / "app-release.apk"
    if not apk.exists():
        raise SystemExit(f"Missing APK: {apk}. Run: flutter build apk --release")

    run("install", "-r", str(apk), check=False)
    run("shell", "am", "force-stop", PACKAGE, check=False)
    run("shell", "am", "start", "-n", f"{PACKAGE}/.MainActivity")
    time.sleep(8)

    # Bottom nav taps for Pixel 7 (~1080x2400).
    tabs = {
        "home": (108, 2280),
        "development": (270, 2280),
        "learning": (540, 2280),
        "my": (810, 2280),
    }

    tap(*tabs["home"])
    screenshot(PHONE / "01-home.png")

    tap(*tabs["development"])
    screenshot(PHONE / "02-development.png")

    tap(*tabs["learning"])
    screenshot(PHONE / "03-learning.png")

    tap(*tabs["home"])
    time.sleep(1)
    tap(540, 900)
    screenshot(PHONE / "04-faith-area.png")

    tap(*tabs["learning"])
    time.sleep(1)
    tap(540, 650)
    screenshot(PHONE / "05-encyclopedia.png")

    # Tablet folders reuse phone shots (valid 9:16 ratio for Play Console).
    from PIL import Image

    for folder in (TABLET7, TABLET10):
        folder.mkdir(parents=True, exist_ok=True)
        for src in sorted(PHONE.glob("*.png")):
            img = Image.open(src)
            target = (1200, 2667) if folder.name == "tablet-7" else (1440, 3200)
            resized = img.resize(target, Image.Resampling.LANCZOS)
            out = folder / src.name
            resized.save(out, optimize=True)
            print(f"tablet copy {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
