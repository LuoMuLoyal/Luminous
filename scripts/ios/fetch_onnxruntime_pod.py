#!/usr/bin/env python3
"""Fill ios/vendor/onnxruntime-c from the official NuGet package.

`download.onnxruntime.ai` presents a certificate for `*.azureedge.net` and
returns 404 for the CocoaPods archives, so `pod install` cannot fetch
`onnxruntime-c`. The Objective-C sources are already vendored next to it.
This script downloads Microsoft.ML.OnnxRuntime at the version pinned in
`ios/vendor/onnxruntime-c/onnxruntime-c.podspec` and unpacks the iOS
xcframework plus the headers that ship inside that slice (they match the
binary, and they include `coreml_provider_factory.h`, which the flat native
headers in the nupkg omit).

The nupkg sha512 is pinned. A version bump without a new pin fails closed.
"""

from __future__ import annotations

import hashlib
import io
import os
import shutil
import stat
import sys
import urllib.error
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
C_PODSPEC = ROOT / "ios" / "vendor" / "onnxruntime-c" / "onnxruntime-c.podspec"
OBJC_PODSPEC = (
    ROOT / "ios" / "vendor" / "onnxruntime-objc" / "onnxruntime-objc.podspec"
)
DEST = ROOT / "ios" / "vendor" / "onnxruntime-c"
XCFRAMEWORK_ZIP = "runtimes/ios/native/onnxruntime.xcframework.zip"
DEVICE_HEADERS = (
    "onnxruntime.xcframework/ios-arm64/onnxruntime.framework/Headers/"
)

# sha512 of the official nupkg bytes. Not the x-ms-meta-sha512 response
# header: that value did not match the body.
NUPKG_SHA512 = {
    "1.25.0": (
        "15b4963111e4095e99f4556e55b9b4b2a22aa494c42d0ece510376af8365c070"
        "13b42b5a2bdc792ced3071877d2c2adb12a65efb9fbf7c2cbd2e0550a933cb20"
    ),
}


def podspec_version(path: Path) -> str:
    for line in path.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if stripped.startswith("s.version"):
            return stripped.split("=", 1)[1].strip().strip("'\"")
    raise SystemExit(f"no s.version in {path}")


def download(version: str) -> bytes:
    url = (
        "https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/"
        f"{version}/microsoft.ml.onnxruntime.{version}.nupkg"
    )
    request = urllib.request.Request(url, headers={"User-Agent": "luminous-ci"})
    try:
        with urllib.request.urlopen(request, timeout=180) as response:
            payload = response.read()
    except urllib.error.URLError as error:
        raise SystemExit(f"failed to download {url}: {error}") from error
    digest = hashlib.sha512(payload).hexdigest()
    expected = NUPKG_SHA512[version]
    if digest != expected:
        raise SystemExit(
            f"NuGet package sha512 mismatch for {version}:\n"
            f"  expected {expected}\n"
            f"  got      {digest}"
        )
    return payload


def safe_members(archive: zipfile.ZipFile, prefix: str) -> list[zipfile.ZipInfo]:
    members: list[zipfile.ZipInfo] = []
    for info in archive.infolist():
        name = info.filename
        if not name.startswith(prefix) or name.endswith("/"):
            continue
        relative = name[len(prefix) :]
        if relative.startswith("/") or ".." in Path(relative).parts:
            raise SystemExit(f"refusing to extract {name}")
        members.append(info)
    if not members:
        raise SystemExit(f"archive has nothing under {prefix}")
    return members


def already_fetched(version: str) -> bool:
    marker = DEST / ".version"
    required = [
        DEST
        / "onnxruntime.xcframework"
        / "ios-arm64"
        / "onnxruntime.framework"
        / "onnxruntime",
        DEST / "Headers" / "onnxruntime_c_api.h",
        DEST / "Headers" / "onnxruntime_cxx_api.h",
        DEST / "Headers" / "coreml_provider_factory.h",
        DEST / "LICENSE",
    ]
    return (
        marker.is_file()
        and marker.read_text(encoding="utf-8").strip() == version
        and all(path.is_file() for path in required)
    )


def install(version: str, payload: bytes) -> None:
    nupkg = zipfile.ZipFile(io.BytesIO(payload))
    if XCFRAMEWORK_ZIP not in nupkg.namelist():
        raise SystemExit(f"nupkg is missing {XCFRAMEWORK_ZIP}")
    if "LICENSE" not in nupkg.namelist():
        raise SystemExit("nupkg is missing LICENSE")

    framework_root = DEST / "onnxruntime.xcframework"
    headers_root = DEST / "Headers"
    # Drop the completion marker before replacing files. A crash mid-extract
    # must not leave the previous marker in place next to a half-written tree.
    marker = DEST / ".version"
    if marker.exists():
        marker.unlink()
    if framework_root.exists():
        shutil.rmtree(framework_root)
    if headers_root.exists():
        shutil.rmtree(headers_root)
    DEST.mkdir(parents=True, exist_ok=True)

    inner = zipfile.ZipFile(io.BytesIO(nupkg.read(XCFRAMEWORK_ZIP)))
    for info in safe_members(inner, "onnxruntime.xcframework/"):
        relative = info.filename[len("onnxruntime.xcframework/") :]
        target = framework_root / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        mode = info.external_attr >> 16
        if stat.S_ISLNK(mode):
            link = inner.read(info).decode()
            if target.exists() or target.is_symlink():
                target.unlink()
            os.symlink(link, target)
            continue
        with inner.open(info) as source, target.open("wb") as sink:
            shutil.copyfileobj(source, sink)
        if mode:
            target.chmod(mode & 0o777)

    header_members = safe_members(inner, DEVICE_HEADERS)
    headers_root.mkdir(parents=True, exist_ok=True)
    for info in header_members:
        name = Path(info.filename).name
        with inner.open(info) as source, (headers_root / name).open("wb") as sink:
            shutil.copyfileobj(source, sink)

    if not (headers_root / "coreml_provider_factory.h").is_file():
        raise SystemExit("device slice headers are missing coreml_provider_factory.h")
    if not (headers_root / "onnxruntime_cxx_api.h").is_file():
        raise SystemExit("device slice headers are missing onnxruntime_cxx_api.h")

    (DEST / "LICENSE").write_bytes(nupkg.read("LICENSE"))
    (DEST / ".version").write_text(version + "\n", encoding="utf-8")


def main() -> None:
    c_version = podspec_version(C_PODSPEC)
    objc_version = podspec_version(OBJC_PODSPEC)
    if c_version != objc_version:
        raise SystemExit(
            f"version mismatch: onnxruntime-c {c_version} vs "
            f"onnxruntime-objc {objc_version}"
        )
    if c_version not in NUPKG_SHA512:
        raise SystemExit(
            f"no sha512 pin for Microsoft.ML.OnnxRuntime {c_version}; "
            "add one to scripts/ios/fetch_onnxruntime_pod.py"
        )
    if already_fetched(c_version):
        print(f"onnxruntime-c {c_version} already present")
        return
    print(f"downloading Microsoft.ML.OnnxRuntime {c_version}")
    install(c_version, download(c_version))
    print(f"installed ios/vendor/onnxruntime-c {c_version}")


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception as error:  # noqa: BLE001 — surface the failure and stop
        print(f"fetch_onnxruntime_pod: {error}", file=sys.stderr)
        sys.exit(1)
