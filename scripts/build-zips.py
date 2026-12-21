#!/usr/bin/env python3
"""Build the shareable zips into dist-zips/: one per skill plus open-skills-all.zip.

Each zip holds the skill folder(s), the installers, INSTALL.txt and LICENSE.
Usage: python3 scripts/build-zips.py   (standard library only, no network)
"""
import os
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "dist-zips"
EXTRAS = ["install/Install.command", "install/install.sh", "install/install.ps1",
          "install/INSTALL.txt", "install/open-skills.example.yml", "LICENSE"]
EXECUTABLE = {"Install.command", "install.sh"}
SKIP = {"config.local.yml", ".DS_Store"}  # personal config never ships


def add(zf, src, arcname):
    info = zipfile.ZipInfo.from_file(src, arcname)
    info.create_system = 3  # Unix, so the executable bit survives unzip (even if built on Windows)
    info.external_attr = (0o100755 if src.name in EXECUTABLE else 0o100644) << 16
    info.compress_type = zipfile.ZIP_DEFLATED
    zf.writestr(info, src.read_bytes())


def pack(zip_name, top, sub, skills):
    tmp = OUT / (zip_name + ".tmp")
    with zipfile.ZipFile(tmp, "w") as zf:
        for rel in EXTRAS:
            add(zf, ROOT / rel, f"{top}/{Path(rel).name}")
        for skill in skills:
            for f in sorted((ROOT / "skills" / skill).rglob("*")):
                if f.is_file() and f.name not in SKIP:
                    add(zf, f, f"{top}/{sub}{f.relative_to(ROOT / 'skills').as_posix()}")
    os.replace(tmp, OUT / zip_name)  # replaces an older zip in place

    # Read it back: everything required is there and the installers are executable.
    with zipfile.ZipFile(OUT / zip_name) as zf:
        modes = {i.filename: i.external_attr >> 16 for i in zf.infolist()}
    wanted = [f"{top}/{Path(rel).name}" for rel in EXTRAS]
    wanted += [f"{top}/{sub}{skill}/SKILL.md" for skill in skills]
    missing = [name for name in wanted if name not in modes]
    not_exec = [n for n in EXECUTABLE if not modes.get(f"{top}/{n}", 0) & 0o111]
    if missing or not_exec:
        sys.exit(f"{zip_name}: missing {missing}, not executable {not_exec}")
    print(f"built dist-zips/{zip_name}  {(OUT / zip_name).stat().st_size} bytes, {len(modes)} files")


# Skills still to be released: own zip only, not in open-skills-all.zip. Empty since v1.2.
V12_COMING = frozenset()


def main():
    skills = sorted(p.parent.name for p in (ROOT / "skills").glob("*/SKILL.md"))
    if not skills:
        sys.exit("no skills found under skills/")
    released = [s for s in skills if s not in V12_COMING]
    coming = [s for s in skills if s in V12_COMING]
    OUT.mkdir(exist_ok=True)
    for skill in skills:
        pack(f"{skill}.zip", f"open-skills-{skill}", "", [skill])
    pack("open-skills-all.zip", "open-skills-all", "skills/", released)
    if coming:
        print(f"v1.2 (coming), packed individually, not in open-skills-all.zip: {', '.join(coming)}")


if __name__ == "__main__":
    main()
