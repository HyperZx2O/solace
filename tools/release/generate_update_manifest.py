#!/usr/bin/env python3
"""Generate the static update manifest the app polls (FD-8).

Usage: generate_update_manifest.py ARTIFACT URL_BASE
Writes update-manifest.json next to ARTIFACT: {version, url, sha256}.
Version is read from apps/mobile/pubspec.yaml unless --version is given.
"""

import hashlib
import json
import re
import sys
from pathlib import Path


def main(argv: list[str]) -> int:
    version = None
    args = [a for a in argv[1:] if not a.startswith("--version=")]
    for a in argv[1:]:
        if a.startswith("--version="):
            version = a.split("=", 1)[1]
    if len(args) != 2:
        print(__doc__)
        return 2
    artifact = Path(args[0])
    url_base = args[1].rstrip("/")
    if version is None:
        pubspec = Path(__file__).resolve().parents[2] / "apps/mobile/pubspec.yaml"
        m = re.search(
            r"^version:\s*([0-9]+\.[0-9]+\.[0-9]+)", pubspec.read_text(), re.M
        )
        if not m:
            print("could not read version from pubspec.yaml", file=sys.stderr)
            return 1
        version = m.group(1)
    digest = hashlib.sha256(artifact.read_bytes()).hexdigest()
    manifest = {
        "version": version,
        "url": f"{url_base}/{artifact.name}",
        "sha256": digest,
    }
    out = artifact.with_name("update-manifest.json")
    out.write_text(json.dumps(manifest, indent=2) + "\n")
    print(f"wrote {out}: {manifest}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
