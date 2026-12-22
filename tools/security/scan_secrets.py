#!/usr/bin/env python3
"""Scans an Android APK or AAB for secret-like strings. Fails (exit 1) on a hit.

Port of scan-secrets.ps1 for Linux/macOS (no pwsh required).
Usage: scan_secrets.py <package>
"""

import re
import sys
import zipfile

# Assignment-like patterns: the ps1 originals (bare "password"/"secret")
# false-positive on framework class names (PasswordTransformationMethod,
# SecretKeySpec, sqlcipher strings) in full APKs. These still catch
# hardcoded credential values in app strings.
PATTERNS = [
    r"api[_-]?key\s*[:=]\s*\S{8,}",
    r"(?:client[_-]?secret|secret[_-]?key)\s*[:=]\s*\S{8,}",
    r"password\s*[:=]\s*\S{8,}",
    r"private[_-]?key\s*[:=]\s*\S{8,}",
    r"AKIA[0-9A-Z]{16}",
    r"AIza[0-9A-Za-z_-]{35}",
]
COMPILED = re.compile("|".join(f"(?:{p})" for p in PATTERNS), re.IGNORECASE)


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: scan_secrets.py <package>", file=sys.stderr)
        return 2
    path = sys.argv[1]
    try:
        archive = zipfile.ZipFile(path)
    except (OSError, zipfile.BadZipFile) as exc:
        print(f"SECRET SCAN FAILED: cannot open APK: {exc}")
        return 1

    hits: list[str] = []
    for name in archive.namelist():
        # Native libraries carry OpenSSL/library format strings like
        # "Private-Key: " — not app secrets. App code lives in dex/assets.
        if name.startswith("lib/") or "/lib/" in name:
            continue
        try:
            data = archive.read(name)
        except (OSError, RuntimeError):
            continue
        text = data.decode("latin-1", errors="ignore")
        for match in COMPILED.finditer(text):
            start = max(0, match.start() - 40)
            ctx = text[start : match.end() + 40].replace("\n", " ")
            hits.append(f"{name}: ...{ctx}...")
            if len(hits) >= 20:
                break
        if len(hits) >= 20:
            break

    if hits:
        print(f"SECRET SCAN FAILED: {len(hits)} hit(s) (first 20)")
        for hit in hits:
            print(hit)
        return 1
    print("Secret scan passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
