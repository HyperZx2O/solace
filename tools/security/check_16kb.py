#!/usr/bin/env python3
"""Fail if any native .so in an APK/AAB has a PT_LOAD alignment < 16 KB.

Android 15+ on 16 KB-page devices requires LOAD segments aligned to 16 KB.
Walks nested APKs inside an AAB. Usage: check_16kb.py app.apk|app.aab [...]
Exit 0 = all aligned (and at least one .so seen), 1 = misaligned/none found.
"""

import io
import struct
import sys
import zipfile

MIN_ALIGN = 16 * 1024


def elf_load_aligns(data: bytes) -> list[int]:
    if len(data) < 52 or data[:4] != b"\x7fELF":
        return []
    is64 = data[4] == 2
    endian = "<" if data[5] == 1 else ">"
    aligns: list[int] = []
    try:
        if is64:
            e_phoff = struct.unpack_from(endian + "Q", data, 32)[0]
            e_phentsize, e_phnum = struct.unpack_from(endian + "HH", data, 54)
            for i in range(e_phnum):
                off = e_phoff + i * e_phentsize
                p_type = struct.unpack_from(endian + "I", data, off)[0]
                if p_type == 1:  # PT_LOAD
                    aligns.append(struct.unpack_from(endian + "Q", data, off + 48)[0])
        else:
            e_phoff = struct.unpack_from(endian + "I", data, 28)[0]
            e_phentsize, e_phnum = struct.unpack_from(endian + "HH", data, 42)
            for i in range(e_phnum):
                off = e_phoff + i * e_phentsize
                p_type = struct.unpack_from(endian + "I", data, off)[0]
                if p_type == 1:
                    aligns.append(struct.unpack_from(endian + "I", data, off + 28)[0])
    except struct.error:
        return []
    return aligns


def check_zip(
    zf: zipfile.ZipFile, prefix: str, failures: list[str], seen: list[int]
) -> None:
    for name in zf.namelist():
        if name.endswith(".so"):
            aligns = elf_load_aligns(zf.read(name))
            seen.append(1)
            bad = [a for a in aligns if a < MIN_ALIGN]
            if bad:
                failures.append(f"{prefix}{name}: LOAD align {bad} < {MIN_ALIGN}")
        elif name.endswith(".apk"):
            with zipfile.ZipFile(io.BytesIO(zf.read(name))) as inner:
                check_zip(inner, f"{prefix}{name}!/", failures, seen)


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print("usage: check_16kb.py <apk|aab> [...]", file=sys.stderr)
        return 1
    failures: list[str] = []
    seen: list[int] = []
    for path in argv[1:]:
        with zipfile.ZipFile(path) as zf:
            check_zip(zf, f"{path}:", failures, seen)
    if failures:
        print("16 KB alignment FAIL:")
        print("\n".join(failures))
        return 1
    if not seen:
        print("16 KB alignment FAIL: no native .so found")
        return 1
    print(f"16 KB alignment OK ({len(seen)} .so files)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
