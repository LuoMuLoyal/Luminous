#!/usr/bin/env python3
"""Static checks for the HarmonyOS ArkWeb shell (no DevEco toolchain needed)."""

from pathlib import Path
import json
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
REQUIRED = [
    "ohos/README.md",
    "ohos/entry/src/main/ets/pages/Index.ets",
    "ohos/entry/src/main/resources/base/profile/main_pages.json",
    "ohos/AppScope/app.json5",
    "scripts/ohos/build_hap.py",
    ".github/workflows/deploy-harmonyos.yml",
]


def main() -> int:
    errors: list[str] = []
    for rel in REQUIRED:
        if not (ROOT / rel).is_file():
            errors.append(f"missing {rel}")

    index = (ROOT / "ohos/entry/src/main/ets/pages/Index.ets").read_text(encoding="utf-8")
    for needle in ["http://luminous.local", "?shell=ohos", "application/wasm", "onInterceptRequest"]:
        if needle not in index:
            errors.append(f"Index.ets missing required marker: {needle}")

    pages = json.loads((ROOT / "ohos/entry/src/main/resources/base/profile/main_pages.json").read_text(encoding="utf-8"))
    if "pages/Index" not in pages.get("src", []):
        errors.append("main_pages.json does not declare pages/Index")

    bundle = json.loads((ROOT / "ohos/AppScope/app.json5").read_text(encoding="utf-8"))["app"]["bundleName"]
    if bundle != "com.devluo.luminous":
        errors.append(f"unexpected bundleName: {bundle}")

    tracked = subprocess.run(
        ["git", "ls-files", "ohos/entry/src/main/resources/rawfile"],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=True,
    ).stdout.strip()
    if tracked:
        errors.append("rawfile/ contains tracked generated Web artifacts")

    if errors:
        for error in errors:
            print(f"ohos-static: {error}", file=sys.stderr)
        return 1
    print("ohos-static: ok")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
