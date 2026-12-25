#!/usr/bin/env python3
"""Build a .deb from an existing Flutter Linux release bundle. Stdlib only.

Layout: bundle -> /opt/solace (binary keeps its $ORIGIN/lib rpath), wrapper
/usr/bin/solace, desktop entry + hicolor icons under /usr/share.
Usage: make_deb.py BUNDLE_DIR VERSION OUTPUT.deb
"""

import io
import os
import sys
import tarfile
import time


def ar_member(name: str, data: bytes) -> bytes:
    header = f"{name:<16}{0:<12}{0:<6}{0:<6}{0o100644:<8}{len(data):<10}`\n".encode()
    pad = b"\n" if len(data) % 2 else b""
    return header + data + pad


def tar_gz(files: dict[str, tuple[bytes, int]]) -> bytes:
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:gz", format=tarfile.PAX_FORMAT) as tf:
        for path, (data, mode) in sorted(files.items()):
            info = tarfile.TarInfo(path)
            info.size = len(data)
            info.mode = mode
            info.mtime = 0
            tf.addfile(info, io.BytesIO(data))
    return buf.getvalue()


def main(argv: list[str]) -> int:
    if len(argv) != 4:
        print(__doc__)
        return 2
    bundle, version, out = argv[1], argv[2], argv[3]
    root = os.path.dirname(os.path.abspath(__file__))
    repo = os.path.abspath(os.path.join(root, "..", ".."))

    data: dict[str, tuple[bytes, int]] = {}
    for dirpath, _dirs, filenames in os.walk(bundle):
        for name in filenames:
            full = os.path.join(dirpath, name)
            rel = os.path.relpath(full, bundle)
            mode = 0o755 if os.access(full, os.X_OK) else 0o644
            with open(full, "rb") as fh:
                data[f"./opt/solace/{rel}"] = (fh.read(), mode)

    data["./usr/bin/solace"] = (b'#!/bin/sh\nexec /opt/solace/solace "$@"\n', 0o755)
    with open(
        os.path.join(repo, "apps/mobile/linux/packaging/com.solace.solace.desktop"),
        "rb",
    ) as fh:
        data["./usr/share/applications/com.solace.solace.desktop"] = (fh.read(), 0o644)
    icons = os.path.join(repo, "apps/mobile/linux/packaging/icons/hicolor")
    for dirpath, _dirs, filenames in os.walk(icons):
        for name in filenames:
            full = os.path.join(dirpath, name)
            rel = os.path.relpath(full, icons)
            with open(full, "rb") as fh:
                data[f"./usr/share/icons/hicolor/{rel}"] = (fh.read(), 0o644)

    control = (
        "Package: solace\n"
        f"Version: {version}\n"
        "Section: utils\n"
        "Priority: optional\n"
        "Architecture: amd64\n"
        "Maintainer: Solace contributors\n"
        "Description: Solace — trauma-recovery companion app\n"
        " Companion, not a replacement for a therapist.\n"
        "Depends: libgtk-3-0, libsecret-1-0\n"
    )
    control_files = {
        "./control": (control.encode(), 0o644),
        "./md5sums": (b"", 0o644),
    }

    deb = (
        b"!<arch>\n"
        + ar_member("debian-binary", b"2.0\n")
        + ar_member("control.tar.gz", tar_gz(control_files))
        + ar_member("data.tar.gz", tar_gz(data))
    )
    with open(out, "wb") as fh:
        fh.write(deb)
    print(f"built {out} ({len(deb)} bytes, {time.strftime('%Y-%m-%d')})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
