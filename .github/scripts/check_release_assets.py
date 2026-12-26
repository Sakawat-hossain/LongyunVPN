"""Keep incomplete LongyunVPN releases in draft."""

from pathlib import Path
import sys


def expected_assets(tag):
    version = tag.removeprefix("v").split("+", 1)[0]
    prefix = f"LongyunVPN-{version}"
    return {
        *(f"{prefix}-windows-{cpu}{suffix}"
          for cpu in ("amd64", "arm64") for suffix in ("-setup.exe", ".zip")),
        *(f"{prefix}-macos-{cpu}.dmg" for cpu in ("amd64", "arm64")),
        *(f"{prefix}-linux-amd64.{ext}" for ext in ("AppImage", "deb", "rpm")),
        *(f"LongyunVPN-{abi}.apk" for abi in ("arm64-v8a", "armeabi-v7a", "x86_64")),
    }


def check_assets(tag, directory):
    expected = expected_assets(tag)
    actual = {file.name for file in directory.iterdir()}
    missing = expected - actual
    unexpected = actual - expected
    invalid = {name for name in expected & actual
               if not (directory / name).is_file() or (directory / name).stat().st_size == 0}
    if missing or unexpected or invalid:
        raise SystemExit(f"Release incomplete. Missing {sorted(missing)}, "
                         f"unexpected {sorted(unexpected)}, empty or invalid {sorted(invalid)}")
    print(f"Verified all {len(expected)} expected package names and sizes for {tag}")


if __name__ == "__main__":
    check_assets(sys.argv[1], Path(sys.argv[2]))
