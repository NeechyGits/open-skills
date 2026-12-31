#!/usr/bin/env python3
"""Extract ZIP archives within shared size, file, ratio and nesting limits.
Python 3.9+, standard library only. SPDX-License-Identifier: MIT
"""
from __future__ import annotations

import argparse
import os
import shutil
import stat
import struct
import sys
import tempfile
import time
import unicodedata
import zipfile
import zlib
from dataclasses import dataclass
from pathlib import Path, PurePosixPath

CHUNK = 64 * 1024


class UnsafeInput(ValueError):
    pass


@dataclass(frozen=True)
class Limits:
    archive_bytes: int = 200 * 1024 * 1024
    total_bytes: int = 200 * 1024 * 1024
    file_bytes: int = 100 * 1024 * 1024
    files: int = 2000
    depth: int = 2
    ratio: float = 100.0
    ratio_floor: int = 1024 * 1024
    central_bytes: int = 8 * 1024 * 1024
    seconds: float = 60.0


def clean(value):
    return "".join(c if unicodedata.category(c)[0] != "C" else "?" for c in str(value))[:400]


def check_directory(stream, limits):
    """Bound the central directory before zipfile allocates its entry list."""
    stream.seek(0, os.SEEK_END)
    size = stream.tell()
    if size > limits.archive_bytes:
        raise UnsafeInput("Archive exceeds the input size limit")
    tail_size = min(size, 65535 + 22)
    stream.seek(size - tail_size)
    tail = stream.read(tail_size)
    pos = tail.rfind(b"PK\x05\x06")
    while pos >= 0:
        if pos + 22 <= len(tail):
            comment = struct.unpack_from("<H", tail, pos + 20)[0]
            if pos + 22 + comment == len(tail):
                break
        pos = tail.rfind(b"PK\x05\x06", 0, pos)
    if pos < 0:
        raise UnsafeInput("Not a supported ZIP archive or ZIP directory is missing")
    _, disk, start_disk, disk_count, count, cd_size, cd_offset, _ = struct.unpack_from(
        "<4s4H2LH", tail, pos)
    end = size - tail_size + pos
    if disk or start_disk or disk_count != count:
        raise UnsafeInput("Multi-disk ZIP archives are not supported")
    if count == 65535 or cd_size == 0xFFFFFFFF or cd_offset == 0xFFFFFFFF:
        if end < 20:
            raise UnsafeInput("Invalid ZIP64 directory")
        stream.seek(end - 20)
        locator = stream.read(20)
        sig, disk64, offset64, disks64 = struct.unpack("<4sLQL", locator)
        if sig != b"PK\x06\x07" or disk64 or disks64 != 1:
            raise UnsafeInput("Invalid or multi-disk ZIP64 directory")
        if offset64 + 56 > end:
            raise UnsafeInput("Invalid ZIP64 directory offset")
        stream.seek(offset64)
        record = stream.read(56)
        values = struct.unpack("<4sQ2H2L4Q", record)
        if values[0] != b"PK\x06\x06":
            raise UnsafeInput("Invalid ZIP64 directory record")
        disk, start_disk, disk_count, count, cd_size, cd_offset = values[4:]
        if disk or start_disk or disk_count != count:
            raise UnsafeInput("Multi-disk ZIP archives are not supported")
        end = offset64
    if count > limits.files:
        raise UnsafeInput("Too many archive entries")
    if cd_size > limits.central_bytes:
        raise UnsafeInput("ZIP directory is too large")
    if cd_offset + cd_size > end:
        raise UnsafeInput("Invalid ZIP directory bounds")
    stream.seek(0)
    return count


def member_path(info):
    name = info.orig_filename
    if not name or "\x00" in name or "\\" in name:
        raise UnsafeInput("Invalid archive path")
    if name.startswith("/") or re_drive(name):
        raise UnsafeInput("Absolute or drive-qualified archive path refused")
    trimmed = name[:-1] if name.endswith("/") else name
    parts = trimmed.split("/")
    if len(name) > 1024 or len(parts) > 64:
        raise UnsafeInput("Archive path is too long or too deep")
    for part in parts:
        if part in ("", ".", "..") or ":" in part:
            raise UnsafeInput("Unsafe archive path refused")
        if any(unicodedata.category(c)[0] == "C" for c in part):
            raise UnsafeInput("Control character in archive path refused")
        if part.endswith((" ", ".")):
            raise UnsafeInput("Ambiguous trailing character in archive path refused")
        stem = part.split(".")[0].upper()
        if stem in {"CON", "PRN", "AUX", "NUL"} | {
                prefix + str(i) for prefix in ("COM", "LPT") for i in range(1, 10)}:
            raise UnsafeInput("Reserved device name in archive path refused")
    mode = (info.external_attr >> 16) & 0xFFFF
    kind = stat.S_IFMT(mode)
    if stat.S_ISLNK(mode):
        raise UnsafeInput("Symbolic links in archives are refused")
    if kind not in (0, stat.S_IFREG, stat.S_IFDIR):
        raise UnsafeInput("Special files in archives are refused")
    if info.flag_bits & 1:
        raise UnsafeInput("Encrypted ZIP entries are not supported")
    if info.compress_type not in (zipfile.ZIP_STORED, zipfile.ZIP_DEFLATED):
        raise UnsafeInput("Unsupported ZIP compression method")
    return PurePosixPath(*parts).as_posix()


def re_drive(name):
    return len(name) >= 2 and name[1] == ":"


def folded(name):
    return unicodedata.normalize("NFC", name).casefold()


class Budget:
    def __init__(self, limits):
        self.limits = limits
        self.files = 0
        self.written = 0
        self.started = time.monotonic()

    def time_check(self):
        if time.monotonic() - self.started > self.limits.seconds:
            raise UnsafeInput("Extraction time limit exceeded")


def extract_stream(stream, root, budget, depth):
    lim = budget.limits
    budget.time_check()
    if depth > lim.depth:
        raise UnsafeInput("Archive nesting depth limit exceeded")
    declared_count = check_directory(stream, lim)
    with zipfile.ZipFile(stream, "r") as archive:
        entries = archive.infolist()
        if len(entries) != declared_count:
            raise UnsafeInput("ZIP directory entry count does not match")
        budget.files += len(entries)
        if budget.files > lim.files:
            raise UnsafeInput("Too many archive entries")

        plan = []
        names = {}
        declared_total = 0
        for info in entries:
            name = member_path(info)
            key = folded(name)
            if key in names:
                raise UnsafeInput("Duplicate or colliding archive paths refused")
            names[key] = info.is_dir()
            if info.file_size < 0 or info.file_size > lim.file_bytes:
                raise UnsafeInput("Declared file size exceeds the limit")
            declared_total += info.file_size
            if declared_total + budget.written > lim.total_bytes:
                raise UnsafeInput("Declared total size exceeds the extraction limit")
            if info.file_size > lim.ratio_floor and (
                    info.compress_size == 0 or info.file_size / info.compress_size > lim.ratio):
                raise UnsafeInput("Declared compression ratio exceeds the limit")
            plan.append((info, name))

        # Check every path component, including implicit parent directories.
        components = {}
        for info, name in plan:
            parts = name.split("/")
            for i in range(1, len(parts) + 1):
                prefix = "/".join(parts[:i])
                key = folded(prefix)
                is_dir = i < len(parts) or info.is_dir()
                old = components.get(key)
                if old is not None and (old != prefix or not is_dir or names.get(key) is False and i < len(parts)):
                    raise UnsafeInput("Conflicting archive file and directory paths")
                if i < len(parts) and names.get(key) is False:
                    raise UnsafeInput("Archive file is also used as a directory")
                if old is not None and not old[1]:
                    raise UnsafeInput("Conflicting archive paths")
                components[key] = (prefix, is_dir)

        for info, name in plan:
            budget.time_check()
            target = root.joinpath(*name.split("/"))
            # Only this process writes to the private staging directory.
            if os.path.commonpath([str(root.resolve()), str(target.resolve())]) != str(root.resolve()):
                raise UnsafeInput("Archive path escapes the extraction directory")
            if info.is_dir():
                target.mkdir(parents=True, exist_ok=True)
                continue
            target.parent.mkdir(parents=True, exist_ok=True)
            actual = 0
            with archive.open(info, "r") as src, open(str(target), "xb") as dst:
                while True:
                    budget.time_check()
                    block = src.read(CHUNK)
                    if not block:
                        break
                    actual += len(block)
                    budget.written += len(block)
                    if actual > lim.file_bytes or budget.written > lim.total_bytes:
                        raise UnsafeInput("Actual extracted size exceeds the limit")
                    if actual > info.file_size:
                        raise UnsafeInput("Actual file size exceeds its declared size")
                    if actual > lim.ratio_floor and (
                            info.compress_size == 0 or actual / info.compress_size > lim.ratio):
                        raise UnsafeInput("Actual compression ratio exceeds the limit")
                    dst.write(block)
            if actual != info.file_size:
                raise UnsafeInput("Extracted file size does not match its declaration")

            # Detect ZIPs by content as well as extension, and count all levels
            # against the same budget.
            with open(str(target), "rb") as f:
                magic = f.read(4)
            nested = magic in (b"PK\x03\x04", b"PK\x05\x06", b"PK\x07\x08") or target.suffix.lower() == ".zip"
            if nested:
                if depth + 1 > lim.depth:
                    raise UnsafeInput("Archive nesting depth limit exceeded")
                nested_name = name + ".extracted"
                key = folded(nested_name)
                if key in components:
                    raise UnsafeInput("Nested extraction path collides with another entry")
                components[key] = (nested_name, True)
                nested_root = root.joinpath(*nested_name.split("/"))
                nested_root.mkdir()
                with open(str(target), "rb") as inner:
                    extract_stream(inner, nested_root, budget, depth + 1)
            elif magic.startswith((b"\x1f\x8b", b"BZh", b"\xfd7zXZ", b"7z\xbc\xaf", b"Rar!", b"\x28\xb5\x2f\xfd")):
                raise UnsafeInput("Unsupported nested compressed file refused")
            else:
                with open(str(target), "rb") as f:
                    f.seek(257)
                    if f.read(5) == b"ustar":
                        raise UnsafeInput("Unsupported nested TAR archive refused")


def publish_tree(source, destination):
    # mkdir is exclusive: never replace an existing destination, even an empty one.
    destination.mkdir(mode=0o700, parents=False, exist_ok=False)
    try:
        for child in source.iterdir():
            os.rename(str(child), str(destination / child.name))
    except BaseException:
        shutil.rmtree(str(destination), ignore_errors=True)
        raise


def safe_extract(archive, destination, limits=None):
    limits = limits or Limits()
    if min(limits.archive_bytes, limits.total_bytes, limits.file_bytes,
           limits.files, limits.ratio, limits.seconds) <= 0 or limits.depth < 0:
        raise UnsafeInput("Limits must be positive; depth may be zero")
    archive = Path(archive)
    destination = Path(os.path.abspath(os.path.expanduser(str(destination))))
    if os.path.lexists(str(destination)):
        raise UnsafeInput("Destination already exists; choose a new destination")
    parent = destination.parent
    if not parent.is_dir():
        raise UnsafeInput("Destination parent directory does not exist")
    staging = Path(tempfile.mkdtemp(prefix=".safe-extract-", dir=str(parent)))
    budget = Budget(limits)
    try:
        flags = os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0) | getattr(os, "O_NONBLOCK", 0) | getattr(os, "O_BINARY", 0)
        fd = os.open(str(archive), flags)
        with os.fdopen(fd, "rb") as stream:
            if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
                raise UnsafeInput("Archive must be a regular file")
            extract_stream(stream, staging, budget, 0)
        publish_tree(staging, destination)
        return {"files": budget.files, "bytes": budget.written}
    finally:
        shutil.rmtree(str(staging), ignore_errors=True)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("archive")
    p.add_argument("destination", help="New directory; must not already exist")
    p.add_argument("--max-mb", type=int, default=200)
    p.add_argument("--max-files", type=int, default=2000)
    p.add_argument("--max-depth", type=int, default=2)
    p.add_argument("--max-ratio", type=float, default=100)
    args = p.parse_args()
    try:
        limits = Limits(total_bytes=args.max_mb * 1024 * 1024,
                        files=args.max_files, depth=args.max_depth, ratio=args.max_ratio)
        result = safe_extract(args.archive, args.destination, limits)
    except (OSError, ValueError, zipfile.BadZipFile, zipfile.LargeZipFile,
            RuntimeError, NotImplementedError, EOFError, zlib.error, struct.error) as e:
        print("Blocked: " + clean(e), file=sys.stderr)
        return 2
    print("Extracted %(files)d entries, %(bytes)d bytes into " % result + clean(args.destination))
    return 0


if __name__ == "__main__":
    sys.exit(main())
