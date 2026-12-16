"""Build the Windows setup program from an existing Flutter release build.

Usage: python tool/build_windows_installer.py [--bundle PATH] [--output-dir PATH]
Run on Windows after `flutter build windows --release`, with Inno Setup 6
installed (ISCC.exe on PATH, in its usual folder, or named by ISCC).

Writes build/packages/reisub-meeting-<version>_windows-setup.exe: the name
the app's updater looks for in a release (see REISUB_UPDATE_URL in app.env).
"""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess

import app_env

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = "reisub-meeting"


def version() -> str:
    text = (ROOT / "pubspec.yaml").read_text(encoding="utf-8")
    match = re.search(r"^version:\s*([0-9.]+)", text, re.MULTILINE)
    if not match:
        raise SystemExit("No version in pubspec.yaml")
    return match.group(1)


def iscc() -> str:
    candidates = [
        os.environ.get("ISCC"),
        shutil.which("ISCC"),
        r"C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
        r"C:\Program Files\Inno Setup 6\ISCC.exe",
    ]
    for candidate in candidates:
        if candidate and Path(candidate).is_file():
            return candidate
    raise SystemExit("Inno Setup 6 (ISCC.exe) not found; set ISCC")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--bundle", type=Path, default=ROOT / "build/windows/x64/runner/Release"
    )
    parser.add_argument("--output-dir", type=Path, default=ROOT / "build/packages")
    args = parser.parse_args()

    if not (args.bundle / "REISUB Meeting.exe").is_file():
        raise SystemExit(f"No Windows release build in {args.bundle}")
    values = app_env.load()
    guid = app_env.require(values, "REISUB_WINDOWS_APP_ID").strip("{}")
    app_version = version()
    name = f"{PACKAGE}-{app_version}_windows-setup"
    args.output_dir.mkdir(parents=True, exist_ok=True)
    system = Path(os.environ.get("SystemRoot", r"C:\Windows")) / "System32"
    subprocess.run(
        [
            iscc(),
            f"/DAppVersion={app_version}",
            f"/DAppGuid={guid}",
            f"/DSourceUrl={app_env.require(values, 'REISUB_SOURCE_URL')}",
            f"/DBundleDir={args.bundle.resolve()}",
            f"/DVcRuntimeDir={system}",
            f"/DIconFile={ROOT / 'windows/runner/resources/app_icon.ico'}",
            f"/DOutputDir={args.output_dir.resolve()}",
            f"/DOutputName={name}",
            str(ROOT / "windows/installer/reisub-meeting.iss"),
        ],
        check=True,
    )
    setup = args.output_dir / f"{name}.exe"
    digest = hashlib.sha256(setup.read_bytes()).hexdigest()
    print(f"Created: {setup}")
    print(f"{digest}  {setup.name}")


if __name__ == "__main__":
    main()
