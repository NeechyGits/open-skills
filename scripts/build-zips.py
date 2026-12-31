#!/usr/bin/env python3
"""Build the shareable zips into dist-zips/.

Packs:
  open-skills-macos.zip       all skills + Mac installers (Install.command, install.sh)
  open-skills-linux.zip       all skills + Linux installer (install.sh)
  open-skills-windows.zip     all skills + Windows installers (Install.cmd, install.ps1), CRLF text
  open-skills-no-scripts.zip  all skills, no installer scripts (for email that blocks scripts)
  open-skills-all.zip         all skills + every installer (universal)
  <skill>.zip                 one skill + every installer
Each pack holds INSTALL.txt, the shared example config and LICENSE.
Also builds the Codex packs (codex-skills-*.zip) from codex/ and install/codex/.
Usage: python3 scripts/build-zips.py   (standard library only, no network)
"""
import os
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "dist-zips"
SKIP = {"config.local.yml", ".DS_Store"}  # personal config never ships
EXECUTABLE = {"Install.command", "install.sh"}
TEXT = {".txt", ".md", ".yml", ".ps1", ".cmd", ".sh", ".command", ".py"}
STAMP = (2026, 12, 31, 0, 0, 0)  # fixed, so a rebuild gives identical zips

INSTALLERS = {
    "macos": ["install/Install.command", "install/install.sh"],
    "linux": ["install/install.sh"],
    "windows": ["install/Install.cmd", "install/install.ps1"],
    "all": ["install/Install.command", "install/install.sh", "install/Install.cmd", "install/install.ps1"],
    "none": [],
}
COMMON = ["install/open-skills.example.yml", "LICENSE"]

MANUAL = """Install by hand (no scripts)
----------------------------
Each skill is a folder with a SKILL.md inside. Copy the skill folders you want
into your skills folder. Create the skills folder first if it does not exist.

  macOS / Linux, in a terminal, from this folder:
    mkdir -p ~/.claude/skills
    cp -R skills/* ~/.claude/skills/          (all skills)
    cp -R skills/token-saver ~/.claude/skills/   (one skill)

  Windows, in PowerShell, from this folder:
    New-Item -ItemType Directory -Force "$HOME\\.claude\\skills" | Out-Null
    Copy-Item -Recurse skills\\* "$HOME\\.claude\\skills\\"          (all skills)
    Copy-Item -Recurse skills\\token-saver "$HOME\\.claude\\skills\\"   (one skill)

  Windows, in File Explorer: open %USERPROFILE%\\.claude in the address bar,
  make a folder named skills inside it, and drag the skill folders in.

  Or unzip this pack and drag the skill folders straight into the skills folder.

For Cursor, use ~/.cursor/skills instead. For one project only, use that
project's .claude/skills folder.
"""

WHAT = """What installing does
--------------------
- Copies the skill(s) into ~/.claude/skills (Claude Code), ~/.cursor/skills
  (Cursor), both, or a folder you choose.
- If a skill with the same name is already there, it is first moved to
  <skills folder>-backups/<name>.bak-<date-time>. Nothing is deleted, and a
  config.local.yml you had is carried over.
- Safe to run again.

Afterwards, start a new Claude Code session and type / followed by the skill
name, for example /token-saver.

Platform notes
--------------
- keyboard-in-use-sign is for macOS only (it needs the Mac Keyboard Sign app).
  On Windows or Linux it is skipped.
- code-map needs Python 3 and a local Graphify install; without Graphify it
  says so and normal search is used instead.

Made by Neech Media. MIT licence (see LICENSE).

Before copying a skill by hand, check that the destination does not already
contain a folder with the same name. Keep your existing folder unless you
have chosen to replace it.

The safety helpers need Python 3.9 or later. Without Python, follow the
manual checks in each skill.
"""

MAC = """Mac
---
1. Unzip the pack (double-click the zip).
2. Open the unzipped folder and double-click Install.command.
3. Answer the two questions, or press Return to accept the defaults.

If macOS Gatekeeper blocks it ("cannot be opened", "unidentified developer"):
right-click Install.command, choose Open, then Open again.
On newer macOS, if there is no Open button: System Settings > Privacy &
Security, scroll down and click Open Anyway. Or use the terminal line below,
which Gatekeeper does not block.

    sh install.sh          asks what to install and where
    sh install.sh --yes    installs everything into ~/.claude/skills, no questions
"""

LINUX = """Linux
-----
1. Unzip the pack, for example:  unzip open-skills-linux.zip
2. In a terminal, go into the unzipped folder and run:

    sh install.sh          asks what to install and where
    sh install.sh --yes    installs everything into ~/.claude/skills, no questions

If the file manager says install.sh is not executable, that does not matter:
"sh install.sh" runs it either way.
"""

WINDOWS = """Windows
-------
1. Unzip the pack (right-click the zip, Extract All).
2. Open the unzipped folder and double-click Install.cmd.
   Or right-click install.ps1 and choose Run with PowerShell.
   Or, in PowerShell, in the unzipped folder:

    powershell -ExecutionPolicy Bypass -File install.ps1

3. Answer the two questions, or press Enter to accept the defaults.

If Windows says the file came from the internet and asks before running it,
choose to run it. The installer needs no admin rights and no network.
To install everything without questions:

    powershell -ExecutionPolicy Bypass -File install.ps1 -Yes
"""

HEAD = """Open Skills - how to install ({label})
{underline}

These are skills for Claude Code. Installing copies the skill folder(s) from
this pack into your skills folder. No admin rights, no network.

"""


def install_txt(kind):
    labels = {"macos": "macOS", "linux": "Linux", "windows": "Windows",
              "all": "macOS, Linux and Windows", "none": "no scripts"}
    label = labels[kind]
    title = f"Open Skills - how to install ({label})"
    out = title + "\n" + "=" * len(title) + "\n\n"
    out += ("These are skills for Claude Code. Installing copies the skill folder(s) from\n"
            "this pack into your skills folder. No admin rights, no network.\n\n")
    if kind == "macos":
        out += MAC
    elif kind == "linux":
        out += LINUX
    elif kind == "windows":
        out += WINDOWS
    elif kind == "all":
        out += MAC + "\n" + LINUX + "\n" + WINDOWS
    else:
        out += ("This pack has no installer scripts, so it can be sent by email services\n"
                "that block scripts. Install by copying the folders, as below.\n\n")
    out += "\n" + MANUAL + "\n" + WHAT
    return out


def to_crlf(data):
    return data.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")


def add_bytes(zf, arcname, data, executable=False, crlf=False):
    if crlf and Path(arcname).suffix.lower() in TEXT:
        data = to_crlf(data)
    info = zipfile.ZipInfo(arcname, date_time=STAMP)
    info.create_system = 3  # Unix, so the executable bit survives unzip (even if built on Windows)
    info.external_attr = (0o100755 if executable else 0o100644) << 16
    info.compress_type = zipfile.ZIP_DEFLATED
    zf.writestr(info, data)


def skill_files(skill):
    base = ROOT / "skills" / skill
    return [f for f in sorted(base.rglob("*")) if f.is_file() and f.name not in SKIP]


def pack(zip_name, top, kind, skills, sub="skills/"):
    crlf = kind == "windows"
    tmp = OUT / (zip_name + ".tmp")
    with zipfile.ZipFile(tmp, "w") as zf:
        for rel in INSTALLERS[kind]:
            src = ROOT / rel
            add_bytes(zf, f"{top}/{src.name}", src.read_bytes(), src.name in EXECUTABLE, crlf)
        add_bytes(zf, f"{top}/INSTALL.txt", install_txt(kind).encode(), False, crlf)
        for rel in COMMON:
            src = ROOT / rel
            add_bytes(zf, f"{top}/{src.name}", src.read_bytes(), False, crlf)
        for skill in skills:
            for f in skill_files(skill):
                arc = f"{top}/{sub}{f.relative_to(ROOT / 'skills').as_posix()}"
                add_bytes(zf, arc, f.read_bytes(), False, crlf)
    os.replace(tmp, OUT / zip_name)

    with zipfile.ZipFile(OUT / zip_name) as zf:
        names = zf.namelist()
        modes = {i.filename: i.external_attr >> 16 for i in zf.infolist()}
        bad = zf.testzip()
    wanted = [f"{top}/{Path(r).name}" for r in INSTALLERS[kind] + COMMON] + [f"{top}/INSTALL.txt"]
    wanted += [f"{top}/{sub}{s}/SKILL.md" for s in skills]
    missing = [n for n in wanted if n not in names]
    not_exec = [n for n in names if Path(n).name in EXECUTABLE and not modes[n] & 0o111]
    scripts = [n for n in names if Path(n).suffix.lower() in {".sh", ".ps1", ".cmd", ".command", ".bat"}
               and not n.startswith(f"{top}/skills/")]
    junk = [n for n in names if Path(n).name in {".DS_Store", "config.local.yml"} or "__MACOSX" in n]
    problems = []
    if bad: problems.append(f"corrupt member {bad}")
    if missing: problems.append(f"missing {missing}")
    if not_exec: problems.append(f"not executable {not_exec}")
    if kind == "none" and scripts: problems.append(f"scripts in script-free pack {scripts}")
    if junk: problems.append(f"junk {junk}")
    if problems:
        sys.exit(f"{zip_name}: " + "; ".join(problems))
    print(f"built dist-zips/{zip_name}  {(OUT / zip_name).stat().st_size} bytes, {len(names)} files")


def main():
    skills = sorted(p.parent.name for p in (ROOT / "skills").glob("*/SKILL.md"))
    if not skills:
        sys.exit("no skills found under skills/")
    OUT.mkdir(exist_ok=True)
    for old in OUT.glob("*.zip"):
        old.unlink()
    pack("open-skills-macos.zip", "open-skills-macos", "macos", skills)
    pack("open-skills-linux.zip", "open-skills-linux", "linux", skills)
    pack("open-skills-windows.zip", "open-skills-windows", "windows", skills)
    pack("open-skills-no-scripts.zip", "open-skills-no-scripts", "none", skills)
    pack("open-skills-all.zip", "open-skills-all", "all", skills)
    for skill in skills:
        pack(f"{skill}.zip", f"open-skills-{skill}", "all", [skill], sub="")
    print(f"{len(skills)} skills: {', '.join(skills)}")


# ---------------------------------------------------------------------------
# Codex packs (v1.4.0). Sources: codex/ (skills) and install/codex/ (installers).
# Same layout as the Claude/Cursor packs, but they install into ~/.agents/skills.

CODEX_INSTALLERS = {
    "macos": ["install/codex/Install.command", "install/codex/install.sh"],
    "linux": ["install/codex/install.sh"],
    "windows": ["install/codex/Install.cmd", "install/codex/install.ps1"],
    "all": ["install/codex/Install.command", "install/codex/install.sh", "install/codex/Install.cmd", "install/codex/install.ps1"],
    "none": [],
}

CODEX_MANUAL = """Install by hand (no scripts)
----------------------------
Each skill is a folder with a SKILL.md inside. Copy the skill folders you want
into your Codex skills folder. Create the skills folder first if it does not
exist.

  macOS / Linux, in a terminal, from this folder:
    mkdir -p ~/.agents/skills
    cp -R skills/* ~/.agents/skills/          (all skills)
    cp -R skills/token-saver ~/.agents/skills/   (one skill)

  Windows, in PowerShell, from this folder:
    New-Item -ItemType Directory -Force "$HOME\\.agents\\skills" | Out-Null
    Copy-Item -Recurse skills\\* "$HOME\\.agents\\skills\\"          (all skills)
    Copy-Item -Recurse skills\\token-saver "$HOME\\.agents\\skills\\"   (one skill)

  Windows, in File Explorer: open %USERPROFILE% in the address bar, make a
  folder named .agents with a folder named skills inside it, and drag the
  skill folders in.

For one project only, use that project's .agents/skills folder instead.
"""

CODEX_WHAT = """What installing does
--------------------
- Copies the skill(s) into ~/.agents/skills (Codex, user-level), the current
  project's .agents/skills, both, or a folder you choose.
- If a skill with the same name is already there, it is first moved to
  <skills folder>-backups/<name>.bak-<date-time>. Nothing is deleted, and a
  config.local.yml you had is carried over.
- Safe to run again.

Afterwards, Codex picks up new skills automatically. If one does not appear,
restart Codex. Mention a skill with $ and its name, for example $token-saver.

Where these work
----------------
Standalone skills work in Codex CLI, the Codex IDE extension and the ChatGPT
desktop app. ChatGPT on the web and mobile only uses skills that come inside a
plugin, so these folders are not for ChatGPT web.

Platform notes
--------------
- keyboard-in-use-sign is for macOS only (it needs the Mac Keyboard Sign app).
  On Windows or Linux it is skipped.
- code-map needs Python 3 and a local Graphify install; without Graphify it
  says so and normal search is used instead.

Made by Neech Media. MIT licence (see LICENSE).

Before copying a skill by hand, check that the destination does not already
contain a folder with the same name. Keep your existing folder unless you
have chosen to replace it.

The safety helpers need Python 3.9 or later. Without Python, follow the
manual checks in each skill.
"""

CODEX_MAC = """Mac
---
1. Unzip the pack (double-click the zip).
2. Open the unzipped folder and double-click Install.command.
3. Answer the two questions, or press Return to accept the defaults.

If macOS Gatekeeper blocks it ("cannot be opened", "unidentified developer"):
right-click Install.command, choose Open, then Open again.
On newer macOS, if there is no Open button: System Settings > Privacy &
Security, scroll down and click Open Anyway. Or use the terminal line below,
which Gatekeeper does not block.

    sh install.sh          asks what to install and where
    sh install.sh --yes    installs everything into ~/.agents/skills, no questions
"""

CODEX_LINUX = """Linux
-----
1. Unzip the pack, for example:  unzip codex-skills-linux.zip
2. In a terminal, go into the unzipped folder and run:

    sh install.sh          asks what to install and where
    sh install.sh --yes    installs everything into ~/.agents/skills, no questions

If the file manager says install.sh is not executable, that does not matter:
"sh install.sh" runs it either way.
"""

CODEX_WINDOWS = """Windows
-------
1. Unzip the pack (right-click the zip, Extract All).
2. Open the unzipped folder and double-click Install.cmd.
   Or right-click install.ps1 and choose Run with PowerShell.
   Or, in PowerShell, in the unzipped folder:

    powershell -ExecutionPolicy Bypass -File install.ps1

3. Answer the two questions, or press Enter to accept the defaults.

If Windows says the file came from the internet and asks before running it,
choose to run it. The installer needs no admin rights and no network.
To install everything without questions:

    powershell -ExecutionPolicy Bypass -File install.ps1 -Yes
"""


def codex_install_txt(kind):
    labels = {"macos": "macOS", "linux": "Linux", "windows": "Windows",
              "all": "macOS, Linux and Windows", "none": "no scripts"}
    title = f"Open Skills for Codex - how to install ({labels[kind]})"
    out = title + "\n" + "=" * len(title) + "\n\n"
    out += ("These are skills for OpenAI Codex (and the ChatGPT desktop app). Installing\n"
            "copies the skill folder(s) from this pack into your Codex skills folder.\n"
            "No admin rights, no network.\n\n")
    if kind == "macos":
        out += CODEX_MAC
    elif kind == "linux":
        out += CODEX_LINUX
    elif kind == "windows":
        out += CODEX_WINDOWS
    elif kind == "all":
        out += CODEX_MAC + "\n" + CODEX_LINUX + "\n" + CODEX_WINDOWS
    else:
        out += ("This pack has no installer scripts, so it can be sent by email services\n"
                "that block scripts. Install by copying the folders, as below.\n\n")
    out += "\n" + CODEX_MANUAL + "\n" + CODEX_WHAT
    return out


def codex_skill_files(skill):
    base = ROOT / "codex" / skill
    return [f for f in sorted(base.rglob("*")) if f.is_file() and f.name not in SKIP]


def codex_pack(zip_name, top, kind, skills, sub="skills/"):
    crlf = kind == "windows"
    tmp = OUT / (zip_name + ".tmp")
    with zipfile.ZipFile(tmp, "w") as zf:
        for rel in CODEX_INSTALLERS[kind]:
            src = ROOT / rel
            add_bytes(zf, f"{top}/{src.name}", src.read_bytes(), src.name in EXECUTABLE, crlf)
        add_bytes(zf, f"{top}/INSTALL.txt", codex_install_txt(kind).encode(), False, crlf)
        for rel in COMMON:
            src = ROOT / rel
            if src.name == "open-skills.example.yml":
                src = ROOT / "install/codex/open-skills.example.yml"
            add_bytes(zf, f"{top}/{src.name}", src.read_bytes(), False, crlf)
        for skill in skills:
            for f in codex_skill_files(skill):
                arc = f"{top}/{sub}{f.relative_to(ROOT / 'codex').as_posix()}"
                add_bytes(zf, arc, f.read_bytes(), False, crlf)
    os.replace(tmp, OUT / zip_name)

    with zipfile.ZipFile(OUT / zip_name) as zf:
        names = zf.namelist()
        modes = {i.filename: i.external_attr >> 16 for i in zf.infolist()}
        bad = zf.testzip()
    wanted = [f"{top}/{Path(r).name}" for r in CODEX_INSTALLERS[kind] + COMMON] + [f"{top}/INSTALL.txt"]
    wanted += [f"{top}/{sub}{s}/SKILL.md" for s in skills]
    problems = []
    missing = [n for n in wanted if n not in names]
    if bad: problems.append(f"corrupt member {bad}")
    if missing: problems.append(f"missing {missing}")
    not_exec = [n for n in names if Path(n).name in EXECUTABLE and not modes[n] & 0o111]
    if not_exec: problems.append(f"not executable {not_exec}")
    scripts = [n for n in names if Path(n).suffix.lower() in {".sh", ".ps1", ".cmd", ".command", ".bat"}
               and not n.startswith(f"{top}/skills/")]
    if kind == "none" and scripts: problems.append(f"scripts in script-free pack {scripts}")
    junk = [n for n in names if Path(n).name in {".DS_Store", "config.local.yml"} or "__MACOSX" in n]
    if junk: problems.append(f"junk {junk}")
    claude = []
    if problems:
        sys.exit(f"{zip_name}: " + "; ".join(problems))
    print(f"built dist-zips/{zip_name}  {(OUT / zip_name).stat().st_size} bytes, {len(names)} files")


def codex_main():
    skills = sorted(p.parent.name for p in (ROOT / "codex").glob("*/SKILL.md"))
    if not skills:
        sys.exit("no Codex skills found under codex/")
    codex_pack("codex-skills-macos.zip", "codex-skills-macos", "macos", skills)
    codex_pack("codex-skills-linux.zip", "codex-skills-linux", "linux", skills)
    codex_pack("codex-skills-windows.zip", "codex-skills-windows", "windows", skills)
    codex_pack("codex-skills-no-scripts.zip", "codex-skills-no-scripts", "none", skills)
    codex_pack("codex-skills-all.zip", "codex-skills-all", "all", skills)
    print(f"{len(skills)} Codex skills: {', '.join(skills)}")


if __name__ == "__main__":
    main()
    codex_main()
