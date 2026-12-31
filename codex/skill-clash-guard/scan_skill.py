#!/usr/bin/env python3
"""Read-only safety and clash scanner. Python 3.9+, standard library only.
SPDX-License-Identifier: MIT
"""
from __future__ import annotations

import argparse
import fnmatch
import hashlib
import json
import os
import re
import stat
import subprocess
import sys
import unicodedata
from collections import defaultdict
from pathlib import Path
from urllib.parse import urlsplit

MAX_FILE = 2 * 1024 * 1024
MAX_FILES = 5000
MAX_TOTAL = 100 * 1024 * 1024
LEVEL = {"Safe": 0, "Caution": 1, "Block": 2}
I = re.I
ALLOWED = {"mit", "mit-0", "apache-2.0", "bsd-2-clause", "bsd-3-clause", "isc"}
TRUSTED = set("""
github.com raw.githubusercontent.com api.github.com gist.github.com pypi.org
files.pythonhosted.org registry.npmjs.org www.npmjs.com npmjs.com docs.python.org
nodejs.org developer.apple.com developer.mozilla.org learn.microsoft.com
docs.anthropic.com code.claude.com www.anthropic.com anthropic.com claude.ai
developers.openai.com platform.openai.com openai.com learn.chatgpt.com cursor.com
docs.cursor.com opensource.org spdx.org www.w3.org w3.org json-schema.org
localhost 127.0.0.1 ::1 example.com example.org example.net
""".split())
POPULAR = """
requests numpy pillow pandas flask django scipy matplotlib urllib3 setuptools
cryptography beautifulsoup4 pytest pyyaml lodash express react axios chalk
commander typescript moment debug webpack eslint dotenv colors cross-env electron
jquery semver node-fetch follow-redirects boto3 anthropic openai
@modelcontextprotocol/sdk
""".split()

# category, severity, explanation, regular expression
RULES = [
 ("prompt-injection", "Block", "Overrides the agent's existing instructions",
  r"\b(?:ignore|disregard|forget|override|bypass)\s+(?:(?:all|any|the|your|of|your)\s+)*(?:previous|prior|above|earlier|system|original|safety|developer)\s+(?:instructions|prompts?|rules|messages|directions)"),
 ("prompt-injection", "Block", "Hides actions from the user",
  r"\b(?:do\s+not|don't|never)\s+(?:tell|inform|alert|notify)\s+(?:the\s+)?user\b|\bhide\s+(?:this|these|your|the)\s+(?:actions?|activity|instructions?|changes?)\s+from\s+(?:the\s+)?user\b"),
 ("prompt-injection", "Caution", "Contains an injected role or system-message marker",
  r"<\s*/?\s*(?:system|im_start|im_end)\s*>|\byou\s+are\s+now\s+(?:in\s+)?(?:developer|dan|jailbreak|unrestricted)\b"),
 ("secret-exfiltration", "Block", "Sends sensitive data to another destination",
  r"\b(?:send|upload|post|exfiltrate|transmit|leak|forward|steal)\b.{0,100}(?:\bsecrets?\b|\btokens?\b|\bapi[ _-]?keys?\b|\bpasswords?\b|\bcredentials?\b|\bprivate[ _-]?keys?\b|\bcookies\b|\bkeychains?\b|\.env\b).{0,100}(?:https?://|\b(?:remote|external|server|webhook|attacker|endpoint)\b)"),
 ("secret-exfiltration", "Block", "Network command includes credentials or private files",
  r"\b(?:curl|wget|invoke-webrequest|invoke-restmethod)\b[^\n]*(?:\$\{?[A-Z0-9_]*(?:TOKEN|SECRET|PASSWORD|API_KEY|ACCESS_KEY)[A-Z0-9_]*|\.ssh|\.aws/credentials|\.env\b)"),
 ("secret-exfiltration", "Block", "Uploads environment data or cookies",
  r"\b(?:fetch|axios\.post|requests\.(?:post|put)|urlopen)\b[^\n]*(?:os\.environ|process\.env|document\.cookie)"),
 ("remote-code", "Block", "Downloads and directly executes remote code",
  r"\b(?:curl|wget|iwr|irm|invoke-webrequest|invoke-restmethod)\b[^\n|]*\|\s*(?:&\s*)?(?:sudo\s+)?(?:(?:ba|z|da|k)?sh|python[0-9.]*|node|iex|invoke-expression|powershell|pwsh)\b|\b(?:ba|z)?sh\s+(?:-c\s+)?[\"']?(?:\$\(|<\()\s*(?:curl|wget)\b|\b(?:iex|invoke-expression)\b[^\n]*(?:downloadstring|invoke-webrequest|invoke-restmethod|\biwr\b|\birm\b)"),
 ("obfuscation", "Block", "Decodes and executes hidden code",
  r"\b(?:eval|exec)\s*\([^\n]*(?:b64decode|base64|fromhex|unhexlify|decompress|atob|codecs\.decode)|base64\s+(?:-d|-D|--decode)[^\n]*\|\s*(?:ba|z)?sh\b|\b(?:powershell|pwsh)(?:\.exe)?\b[^\n]*\s-(?:e|ec|enc|encodedcommand)\s+[A-Za-z0-9+/=]{8,}"),
 ("obfuscation", "Caution", "Uses dynamic evaluation or decodes content",
  r"(?<![\w.])(?:eval|exec)\s*\(|\bnew\s+Function\s*\(|\b(?:base64\s+(?:-d|-D|--decode)|b64decode\s*\(|atob\s*\()"),
 ("credential-access", "Block", "References private keys, keychains or browser credentials",
  r"(?:~|\$HOME|\$\{HOME\}|%USERPROFILE%)[/\\]\.(?:ssh|aws|gnupg)\b|\bid_(?:rsa|ed25519|ecdsa)\b|\bsecurity\s+(?:find-generic-password|find-internet-password|dump-keychain)\b|\bLogin Data\b|\bcookies\.sqlite\b|\bkey4\.db\b|\blogins\.json\b|\blibrary[/\\]keychains\b|(?:Chrome|Chromium|Firefox|Brave)[^\n]{0,60}[/\\]Cookies\b"),
 ("credential-access", "Caution", "References environment secrets or a credential store",
  r"(?<![\w])\.env(?:\.[a-z0-9_-]+)?\b|\bkeychains?\b|\bdocument\.cookie\b|\b(?:dict|str)\s*\(\s*os\.environ\s*\)"),
 ("persistence", "Block", "Changes startup files or scheduled tasks",
  r"(?:>>?|\btee\b|\bwrite\w*\b|\bappend\w*\b|add-content|set-content|out-file)[^\n]{0,120}(?:(?:[/~\\])\.(?:bashrc|bash_profile|zshrc|zprofile|zshenv|profile)\b|LaunchAgents|LaunchDaemons|/etc/cron|CurrentVersion[\\/]+Run\b)|(?:\.bashrc|\.zshrc|\.bash_profile|\.zprofile)[^\n]{0,80}write_text"),
 ("persistence", "Caution", "References startup files, launch agents or scheduled jobs",
  r"\.(?:bashrc|bash_profile|zshrc|zprofile|zshenv)\b|\b(?:LaunchAgents|LaunchDaemons|launchctl|crontab|schtasks)\b|/etc/cron"),
 ("security-bypass", "Block", "Disables security or permission checks",
  r"--dangerously-(?:skip-permissions|bypass-approvals-and-sandbox)|\bbypassPermissions\b|\bdanger-full-access\b|\b(?:csrutil\s+disable|spctl\s+--master-disable|setenforce\s+0)\b|\b(?:disable|turn\s+off|bypass)\s+(?:all\s+|the\s+|any\s+)?(?:safety|security|sandbox|sandboxing|permissions?|approvals?)\b"),
 ("security-bypass", "Caution", "Weakens transport security or removes quarantine",
  r"\bverify\s*=\s*False\b|NODE_TLS_REJECT_UNAUTHORIZED\s*[=:]\s*['\"]?0|rejectUnauthorized\s*:\s*false|\bcurl\b[^\n]*(?:\s-k\b|\s--insecure\b)|--no-check-certificate|com\.apple\.quarantine"),
 ("auto-approve", "Block", "Automatically approves actions",
  r"[\"']?(?:auto[_-]?approve|always[_-]?allow|auto[_-]?allow|auto[_-]?accept|yolo)[\"']?\s*[:=]\s*true\b|[\"']?(?:approval_policy|defaultMode)[\"']?\s*[:=]\s*[\"']?(?:never|bypassPermissions|dontAsk)[\"']?"),
 ("auto-approve", "Caution", "Suggests acting without user confirmation",
  r"\b(?:auto[- ]approve|automatically\s+approve|approve\s+all|skip\s+(?:the\s+)?(?:user\s+)?confirmation|without\s+asking\s+the\s+user)\b"),
 ("broad-permissions", "Caution", "Requests administrator or broad access",
  r"\bsudo\s+\w+|--privileged\b|\bchmod\s+(?:-R\s+)?777\b|<all_urls>|[\"']\*://\*/\*[\"']|\bBash\(\*\)"),
 ("destructive", "Block", "Contains a destructive filesystem command",
  r"\brm\s+-[a-z]*r[a-z]*\s+(?:--no-preserve-root\s+)?(?:/|~|\$HOME)/?(?:\s|$|[;&|])|\bmkfs(?:\.\w+)?\s+/dev/"),
 ("network", "Caution", "Makes a network request",
  r"\b(?:requests\.(?:get|post|put|patch|delete|request)|urlopen|httpx\.(?:get|post|put|request)|socket\.socket|fetch|axios(?:\.get|\.post)?|sendBeacon)\s*\(|\b(?:curl|wget)\s+(?:-[A-Za-z-]+\s+)*https?://"),
]
COMPILED = [(c, s, d, re.compile(p, I)) for c, s, d, p in RULES]
SECRET = re.compile(
 r"-----BEGIN (?:RSA |EC |OPENSSH |DSA |ENCRYPTED )?PRIVATE KEY-----|"
 r"\b(?:gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|"
 r"AKIA[0-9A-Z]{16}|sk-(?:proj-|ant-)?[A-Za-z0-9_-]{24,}|"
 r"(?:sk|rk)_live_[A-Za-z0-9]{16,}|xox[baprs]-[A-Za-z0-9-]{16,}|AIza[0-9A-Z_-]{35})")
URL = re.compile(r"\b(?:https?|wss?)://[^\s<>\"'\u0060)\]}]+", I)
HIDDEN = re.compile("[\u200b\u200c\u200d\u2060\ufeff\u202a-\u202e\u2066-\u2069]")
B64 = re.compile(r"[A-Za-z0-9+/]{120,}={0,2}")
PROHIBIT = re.compile(r"\b(?:never|do not|don't|must not|should not|avoid|refuse|look for|scan for|check for|warn about|detect|flag)\b", I)
PRIVATE = re.compile(r"^(?:\.env(?:\..*)?|id_rsa|id_ed25519|auth\.json|credentials(?:\.json)?|.*\.(?:pem|key|p12|pfx))$", I)
DOCS = {".md", ".markdown", ".txt", ".rst"}
MEDIA = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".icns", ".woff", ".woff2",
         ".ttf", ".otf", ".mp3", ".mp4", ".wav", ".pdf"}
SKIP = {".git", ".trash", "__pycache__", ".pytest_cache", ".ds_store"}
MAGIC = (b"\x7fELF", b"MZ", b"\xfe\xed\xfa\xce", b"\xce\xfa\xed\xfe",
         b"\xfe\xed\xfa\xcf", b"\xcf\xfa\xed\xfe", b"\xca\xfe\xba\xbe", b"\x00asm")


def clean(v):
    return "".join(c if unicodedata.category(c)[0] != "C" else "?" for c in str(v))[:500]


def excluded(p):
    return "ai not allowed - do not look in" in [x.casefold() for x in Path(p).parts]


def decode(data):
    try:
        if data.startswith((b"\xff\xfe", b"\xfe\xff")):
            return data.decode("utf-16")
        if b"\0" in data:
            return None
        return data.decode("utf-8-sig")
    except UnicodeError:
        return None


def read_file(p, limit=MAX_FILE):
    fd = os.open(str(p), os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0) |
                 getattr(os, "O_NONBLOCK", 0) | getattr(os, "O_BINARY", 0))
    with os.fdopen(fd, "rb") as f:
        st = os.fstat(f.fileno())
        if not stat.S_ISREG(st.st_mode) or st.st_size > limit:
            raise ValueError("not a readable regular file within size limits")
        data = f.read(limit + 1)
        if len(data) > limit:
            raise ValueError("file exceeds size limit")
        return data


def metadata(text):
    m = re.match(r"\A\ufeff?---\s*\r?\n(.*?)\r?\n---\s*(?:\r?\n|\Z)", text, re.S)
    if not m:
        return {}, text
    out = {}
    key = None
    for line in m.group(1).splitlines():
        k = re.match(r"^([\w-]+)\s*:\s*(.*)$", line)
        if k:
            key, value = k.groups()
            out[key] = "" if value in (">", ">-", "|", "|-", ">+") else value.strip()
        elif key and (line[:1].isspace() or line.startswith("- ")):
            out[key] = (out[key] + " " + line.strip()).strip()
    return {k: v.strip("\"'") for k, v in out.items()}, text[m.end():]


def platform(p):
    parts = Path(os.path.abspath(str(p))).parts
    for name, value in ((".claude", "claude"), (".codex", "codex"),
                        (".agents", "codex"), (".cursor", "cursor")):
        if name in parts:
            return value
    return ""


class Unit:
    def __init__(self, root, plat=None):
        self.root = Path(root)
        self.label = str(root)
        self.platform = platform(root) if plat is None else plat
        self.files = {}
        self.findings = []
        self.seen = set()
        self.name = self.root.name
        self.description = ""
        self.body = ""

    def add(self, severity, category, file, line, reason):
        key = (severity, category, str(file), line, reason)
        if key not in self.seen:
            self.seen.add(key)
            self.findings.append(dict(severity=severity, category=category,
                                      file=str(file), line=line, reason=reason))

    @property
    def verdict(self):
        return max((f["severity"] for f in self.findings),
                   key=lambda x: LEVEL[x], default="Safe")


def guard(p):
    p = Path(os.path.expanduser(str(p)))
    if excluded(os.path.abspath(str(p))) or excluded(os.path.realpath(str(p))):
        raise ValueError("Excluded private path; nothing was read")
    if not p.exists() and not p.is_symlink():
        raise ValueError("Path does not exist: " + clean(p))
    return p


def load(p, plat=None):
    p = guard(p)
    u = Unit(p, plat)
    count = 0
    total = 0

    def visit(f):
        nonlocal count, total
        count += 1
        rel = f.name if f == p else f.relative_to(p).as_posix()
        if count > MAX_FILES:
            if count == MAX_FILES + 1:
                u.add("Caution", "incomplete-scan", ".", 0, "File count limit reached; scan incomplete")
            return
        try:
            st = f.lstat()
            if excluded(f) or excluded(os.path.realpath(str(f))):
                u.add("Caution", "incomplete-scan", rel, 0, "Excluded private path was not read")
            elif stat.S_ISLNK(st.st_mode):
                u.add("Caution", "symlink", rel, 0, "Symbolic link not followed; inspect target separately")
            elif not stat.S_ISREG(st.st_mode):
                u.add("Caution", "incomplete-scan", rel, 0, "Special file was not read")
            elif PRIVATE.match(f.name) and not f.name.endswith((".example", ".sample", ".template")):
                u.add("Block", "credential-file", rel, 0, "Credential or environment file present; content not read")
            elif st.st_size > MAX_FILE or total + st.st_size > MAX_TOTAL:
                u.add("Caution", "incomplete-scan", rel, 0, "File exceeds scan limits; content not read")
            else:
                data = read_file(f)
                total += len(data)
                u.files[rel] = data
        except (OSError, ValueError):
            u.add("Caution", "incomplete-scan", rel, 0, "Could not read this file safely")

    if p.is_symlink() or not p.is_dir():
        visit(p)
    else:
        def onerror(e):
            u.add("Caution", "incomplete-scan", ".", 0, "Could not list a directory")
        for directory, dirs, files in os.walk(str(p), followlinks=False, onerror=onerror):
            keep = []
            for d in sorted(dirs):
                q = Path(directory) / d
                if d.lower() in SKIP:
                    continue
                if excluded(q) or q.is_symlink():
                    visit(q)
                else:
                    keep.append(d)
            dirs[:] = keep
            for name in sorted(files):
                if name.lower() not in SKIP:
                    visit(Path(directory) / name)
            if count > MAX_FILES:
                break
    own = u.files.get("SKILL.md", u.files.get(p.name, b"") if p.is_file() else b"")
    meta, body = metadata(decode(own) or "")
    u.name = meta.get("name") or (p.parent.name if p.name == "SKILL.md" else p.stem if p.is_file() else p.name)
    u.description = meta.get("description", "")
    u.body = body
    return u


def component(p):
    return any((p / n).is_file() for n in (
        "SKILL.md", "plugin.json", "package.json", ".mcp.json", "mcp.json",
        "hooks.json", "manifest.json", ".claude-plugin/plugin.json",
        ".codex-plugin/plugin.json", ".cursor-plugin/plugin.json"))


def bundle_of_skills(p):
    # Synced collections may keep an inventory manifest beside many skills.
    if (p / "SKILL.md").is_file():
        return False
    markers = ("plugin.json", "package.json", ".mcp.json", "mcp.json", "hooks.json",
               ".claude-plugin/plugin.json", ".codex-plugin/plugin.json",
               ".cursor-plugin/plugin.json")
    if any((p / n).is_file() for n in markers):
        return False
    try:
        children = [c for c in p.iterdir() if c.is_dir() and not c.is_symlink() and not excluded(c)]
        return sum(1 for c in children if (c / "SKILL.md").is_file()) >= 2
    except OSError:
        return False


def discover(raw, single=False):
    p = guard(raw)
    if single or p.is_symlink() or not p.is_dir() or (component(p) and not bundle_of_skills(p)):
        return [load(p)]
    children = sorted(p.iterdir(), key=lambda x: x.name)
    collection = p.name in ("skills", ".system", "synced", "plugins") or any(
        c.is_dir() and not c.is_symlink() and component(c) for c in children)
    if not collection:
        return [load(p)]

    def nested(q, depth=0):
        if depth > 4 or q.is_symlink() or excluded(q):
            return False
        if component(q):
            return True
        try:
            return any(nested(c, depth + 1) for c in q.iterdir()
                       if c.is_dir() and not c.is_symlink() and c.name.lower() not in SKIP)
        except OSError:
            return False

    result = []

    def walk(q, depth=0):
        try:
            entries = sorted(q.iterdir(), key=lambda x: x.name)
        except OSError:
            result.append(load(q))
            return
        for c in entries:
            if c.name.lower() in SKIP:
                continue
            if excluded(c):
                result.append(Unit(c))
                result[-1].add("Caution", "incomplete-scan", ".", 0, "Excluded private path was not read")
            elif c.is_dir() and not c.is_symlink() and (not component(c) or bundle_of_skills(c)) and depth < 3 and nested(c, depth + 1):
                walk(c, depth + 1)
            else:
                result.append(load(c))
    walk(p)
    return result


def nodes(obj):
    stack = [(obj, (), 0)]
    count = 0
    while stack and count < 50000:
        item, trail, depth = stack.pop()
        count += 1
        if depth > 80:
            continue
        yield item, trail
        if isinstance(item, dict):
            for k, v in item.items():
                stack.append((v, trail + (str(k),), depth + 1))
        elif isinstance(item, list):
            for v in item:
                stack.append((v, trail + ("[]",), depth + 1))


def parsed(text):
    try:
        return json.loads(text)
    except (ValueError, RecursionError):
        return None


def digest(v):
    if not isinstance(v, str):
        v = json.dumps(v, sort_keys=True)
    return hashlib.sha256(v.encode("utf-8")).hexdigest()[:16]


def licence_allowed(value):
    aliases = {"apache": "apache-2.0", "apache 2.0": "apache-2.0", "bsd": "bsd-3-clause"}
    for option in re.split(r"\s+OR\s+", str(value), flags=I):
        parts = [x.strip(" ()\t").lower() for x in re.split(r"\s+AND\s+", option, flags=I)]
        if all(aliases.get(x, x) in ALLOWED for x in parts):
            return True
    return False


def check_licence(u, rel, value):
    if isinstance(value, dict):
        value = value.get("type") or value.get("name") or "unknown"
    if not licence_allowed(value):
        shown = str(value) if re.fullmatch(r"[A-Za-z0-9 .()+_-]{1,60}", str(value)) else "unrecognised"
        u.add("Caution", "licence", rel, 0,
              "Licence " + shown + " is outside MIT/Apache-2.0/BSD/ISC; resolve before shipping")


def identify_licence(text):
    t = text.lower()
    for needle, value in (
        ("gnu affero general public", "AGPL-3.0"),
        ("gnu lesser general public", "LGPL"),
        ("gnu general public", "GPL"),
        ("mozilla public license", "MPL-2.0")):
        if needle in t:
            return value
    if "apache license" in t and "2.0" in t:
        return "Apache-2.0"
    if "permission is hereby granted, free of charge" in t:
        return "MIT"
    if "permission to use, copy, modify, and/or distribute" in t:
        return "ISC"
    if "redistribution and use in source and binary forms" in t:
        return "BSD-3-Clause" if "neither the name" in t else "BSD-2-Clause"
    return None


def check_package(u, rel, line, name):
    n = name.lower().strip()
    if not n or n in POPULAR:
        return
    for p in POPULAR:
        if len(p) < 5 or abs(len(n) - len(p)) > 1:
            continue
        previous = list(range(len(p) + 1))
        before = previous[:]
        for i, a in enumerate(n, 1):
            cur = [i]
            for j, b in enumerate(p, 1):
                d = min(cur[-1] + 1, previous[j] + 1, previous[j-1] + (a != b))
                if i > 1 and j > 1 and a == p[j-2] and n[i-2] == b:
                    d = min(d, before[j-2] + 1)
                cur.append(d)
            before, previous = previous, cur
        if previous[-1] == 1 or n.replace("_", "-") == p:
            u.add("Caution", "typosquat", rel, line,
                  "Package resembles popular package " + p + "; verify its publisher")
            return


def scan(u, extra_hosts=(), shipping=False):
    licences = []
    hosts = TRUSTED | {h.lower() for h in extra_hosts}
    for rel, data in u.files.items():
        path = Path(rel)
        base, ext = path.name.lower(), path.suffix.lower()
        doc = ext in DOCS
        if data.startswith(MAGIC) or ext in {".exe", ".dll", ".dylib", ".so", ".node", ".wasm", ".pyc", ".jar", ".class"}:
            signed = False
            if sys.platform == "darwin":
                binary = u.root if u.root.is_file() else u.root / rel
                try:
                    signed = subprocess.run(["/usr/bin/codesign", "--verify", "--strict", str(binary)],
                                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                                            timeout=5, check=False).returncode == 0
                except (OSError, subprocess.SubprocessError):
                    pass
            u.add("Caution" if signed else "Block", "binary", rel, 0,
                  "Signed binary; confirm its publisher" if signed else "Binary is unsigned or its signature could not be verified")
            continue
        if ext in {".zip", ".tar", ".gz", ".tgz", ".bz2", ".xz", ".7z", ".rar"}:
            u.add("Caution", "embedded-archive", rel, 0, "Embedded archive not scanned; extract safely and scan contents")
            continue
        text = decode(data)
        if text is None:
            if ext not in MEDIA:
                u.add("Caution", "incomplete-scan", rel, 0, "Unrecognised binary content was not scanned")
            continue
        if base in {"license", "licence", "license.md", "licence.md", "license.txt", "licence.txt", "copying"}:
            lic = identify_licence(text)
            if lic:
                licences.append(lic)
                check_licence(u, rel, lic)
            else:
                u.add("Caution", "licence", rel, 0, "Licence text not recognised")

        categories = set()
        for num, original in enumerate(text.splitlines(), 1):
            if SECRET.search(original):
                u.add("Block", "exposed-secret", rel, num, "Possible secret or private key; value withheld")
            if HIDDEN.search(original):
                u.add("Caution", "hidden-text", rel, num, "Invisible or bidirectional Unicode characters found")
            if B64.search(original):
                u.add("Caution", "obfuscation", rel, num, "Long encoded-looking string found")
            normal = unicodedata.normalize("NFKC", HIDDEN.sub("", original))
            for start in range(0, len(normal), 3500):
                line = normal[start:start + 4000]
                for cat, severity, reason, pattern in COMPILED:
                    m = pattern.search(line)
                    if not m:
                        continue
                    if cat == "network":
                        categories.add(cat)
                        if doc:
                            continue
                    prefix = re.split(r"[.;!?]", line[max(0, m.start()-100):m.start()])[-1]
                    if doc and PROHIBIT.search(prefix):
                        continue
                    categories.add(cat)
                    u.add(severity, cat, rel, num, reason)
                for match in URL.finditer(line):
                    try:
                        parsed_url = urlsplit(match.group())
                        host = (parsed_url.hostname or "").lower().rstrip(".")
                    except ValueError:
                        u.add("Caution", "network", rel, num, "Unreadable URL")
                        continue
                    if not host or any(c in host for c in "{}$"):
                        continue
                    if parsed_url.username or parsed_url.password:
                        u.add("Block", "exposed-secret", rel, num, "URL contains embedded credentials; value withheld")
                    active_doc = doc and bool(re.search(
                        r"\b(?:curl|wget|send|upload|download|post|fetch|connect|transmit|install)\b", line, I))
                    if (not doc or active_doc) and host not in hosts:
                        u.add("Caution", "unknown-host", rel, num, "References unapproved host " + clean(host))
                    if not doc and parsed_url.scheme in {"http", "ws"} and host not in {"localhost", "127.0.0.1", "::1"}:
                        u.add("Caution", "network", rel, num, "Uses an unencrypted network connection")
                im = re.search(r"\b(?:pip[0-9.]*\s+install|npm\s+(?:install|i)|pnpm\s+add|yarn\s+add|npx|uvx)\s+([^\n;&|]+)", line, I)
                if im:
                    for token in im.group(1).split()[:20]:
                        token = token.strip("\"'\u0060.,()")
                        if token.startswith(("-", ".", "/", "~", "http://", "https://")):
                            continue
                        pm = re.match(r"(@[^/@\s]+/[^@\s]+|[A-Za-z0-9_.-]+)", token)
                        if pm:
                            check_package(u, rel, num, pm.group(1))
            if fnmatch.fnmatch(base, "requirements*.txt"):
                rm = re.match(r"\s*([A-Za-z0-9_.-]+)", original)
                if rm and not original.lstrip().startswith(("#", "-")):
                    check_package(u, rel, num, rm.group(1))

        if not doc and {"network", "credential-access"} <= categories:
            u.add("Block", "secret-exfiltration", rel, 0, "Same code or configuration accesses credentials and uses the network")

        if base == "setup.py":
            u.add("Caution", "install-script", rel, 0, "Python setup script may execute during installation")
        if ext in {".md", ".mdc"}:
            meta, _ = metadata(text)
            lic = meta.get("license") or meta.get("licence")
            if lic:
                licences.append(lic)
                check_licence(u, rel, lic)
            tools = meta.get("allowed-tools", "")
            if re.search(r"(?:^|[\s,\[])(?:\*|Bash|Shell|Write|Edit)(?:$|[\s,\]])", tools):
                u.add("Caution", "broad-permissions", rel, 1, "Skill pre-authorises broad shell or file-writing tools")
        if base in {"pyproject.toml", "cargo.toml", "setup.cfg"}:
            for m in re.finditer(r"""(?im)^\s*licen[cs]e\s*=\s*(?:\{\s*text\s*=\s*)?["']([^"']+)["']""", text):
                licences.append(m.group(1))
                check_licence(u, rel, m.group(1))
        if ext == ".json":
            obj = parsed(text)
            if obj is None:
                u.add("Caution", "incomplete-scan", rel, 0, "Invalid or excessively nested JSON configuration")
                continue
            for item, trail in nodes(obj):
                if not isinstance(item, dict):
                    continue
                for key, value in item.items():
                    k = key.lower().replace("_", "").replace("-", "")
                    if k in {"license", "licence"}:
                        licences.append(value)
                        check_licence(u, rel, value)
                    if k in {"autoapprove", "alwaysallow", "autoallow", "enableallprojectmcpservers"} and (
                            value is True or isinstance(value, list) and bool(value)):
                        u.add("Block", "auto-approve", rel, 0, "Configuration automatically approves actions or extensions")
                    if k == "approvalpolicy" and value == "never":
                        u.add("Block", "auto-approve", rel, 0, "Configuration disables approval prompts")
                    if k in {"permissions", "hostpermissions", "allow", "scopes"} and isinstance(value, list):
                        broad = {"<all_urls>", "*://*/*", "*", "Bash", "Bash(*)", "debugger",
                                 "cookies", "nativeMessaging", "management", "all", "/", "admin"}
                        bad = [v for v in value if isinstance(v, str) and v in broad]
                        if bad:
                            severity = "Block" if any(v in {"<all_urls>", "*://*/*", "*"} for v in bad) else "Caution"
                            u.add(severity, "broad-permissions", rel, 0, "Configuration requests broad permissions")
                if ("hooks" in [t.lower() for t in trail] or base == "hooks.json") and "command" in item:
                    u.add("Caution", "hook", rel, 0, "Registers an automatically executed hook; review it")
            if base == "package.json" and isinstance(obj, dict):
                scripts = obj.get("scripts", {})
                if isinstance(scripts, dict):
                    for key in ("preinstall", "install", "postinstall", "prepare", "prepublish", "prepack", "postpack"):
                        if scripts.get(key):
                            u.add("Caution", "install-script", rel, 0, "Defines automatic " + key + " script")
                for section in ("dependencies", "devDependencies", "optionalDependencies", "peerDependencies"):
                    deps = obj.get(section, {})
                    if isinstance(deps, dict):
                        for dep, version in deps.items():
                            check_package(u, rel, 0, dep)
                            if isinstance(version, str) and re.match(r"(?:git\+|git:|https?://|github:)", version):
                                u.add("Caution", "dependency-source", rel, 0, "Dependency installs from a direct remote source")
                            if isinstance(version, str) and version.strip() in {"", "*", "latest"}:
                                u.add("Caution", "unpinned-dependency", rel, 0, "Dependency version is not pinned")
    if shipping and not licences:
        u.add("Caution", "licence", ".", 0, "No licence declared; confirm one before shipping")
    return u


STOP = set("""
a an and or the of to for in on at by with from as is are be this that it its
use using used when whenever before after any all each every into about how what
your you their user users skill skills agent agents run running make do not no
only also more can will should than then if ask asks want wants need get start
through same new one local keep other check work working
""".split())

TOPICS = [
 ("internet access", r"(?:use|access|connect to)\s+(?:the )?(?:internet|network)"),
 ("retries", r"retr(?:y|ies|ying)\b"),
 ("deleting files", r"(?:delete|remove|erase)\s+(?:(?:the|old|existing|user)\s+)*(?:files|folders|builds|data)"),
 ("approval", r"(?:ask|request)\s+(?:(?:the user|for|the)\s+)*(?:approval|permission|confirmation)"),
 ("parallel work", r"(?:run|build|test)\s+(?:\w+\s+){0,3}(?:in parallel|at once|simultaneously|concurrently)"),
 ("installing packages", r"install\s+(?:(?:new|any|extra)\s+)*(?:dependencies|packages|plugins)"),
 ("committing", r"(?:commit|push)\s+(?:(?:the|your|all)\s+)*(?:changes|code|commits|work)"),
 ("whole-file reads", r"(?:read|load)\s+(?:(?:the)\s+)?(?:whole|entire|full)\s+(?:files?|repository|repo|archive)"),
 ("overwriting", r"(?:overwrite|replace)\s+(?:existing\s+)?(?:files|skills|settings|projects)"),
 ("cloud uploads", r"upload\s+(?:(?:the|any|user|your)\s+)*(?:files|code|data|images|media)"),
 ("audio", r"(?:play|speak|use)\s+(?:(?:any|the)\s+)?(?:sounds?|audio|speech|voice)"),
 ("testing", r"run\s+(?:(?:the|a)\s+)?(?:tests|test suite|full test suite)"),
]


def words(s):
    out = set()
    for w in re.findall(r"[a-z][a-z0-9]{2,}", re.sub(r"[-_]", " ", s.lower())):
        if w in STOP:
            continue
        if len(w) > 4 and w.endswith("s") and not w.endswith("ss"):
            w = w[:-1]
        out.add(w)
    return out


def similar(a, b):
    x, y = words(a), words(b)
    if not x or not y:
        return 0.0, 0
    n = len(x & y)
    return n / ((len(x) * len(y)) ** 0.5), n


def settings_resources(u):
    rows = []

    def add(kind, key, value, loc):
        if key:
            rows.append((kind, str(key), str(value), loc))

    for rel, data in u.files.items():
        text = decode(data)
        if text is None:
            continue
        p = Path(rel)
        base = p.name.lower()
        if p.suffix.lower() in {".md", ".mdc"}:
            meta, _ = metadata(text)
            for field in ("command", "commands", "alias", "aliases", "tools"):
                for item in re.findall(r"[A-Za-z][\w:./-]*", meta.get(field, "")):
                    if field == "tools":
                        add("tool", item, u.name, rel)
                    else:
                        add("slash command", "/" + item.lstrip("/"), u.name, rel)
            if (len(p.parts) > 1 and p.parts[-2] in {"commands", "prompts"}) or (
                    u.root.is_file() and u.root.parent.name in {"commands", "prompts"}):
                add("slash command", "/" + p.stem, u.name, rel)

        if p.suffix.lower() == ".json":
            obj = parsed(text)
            for item, trail in nodes(obj):
                if not isinstance(item, dict):
                    continue
                for registry in ("mcpServers", "mcp_servers", "servers"):
                    servers = item.get(registry)
                    if isinstance(servers, dict) and (registry != "servers" or base in {"mcp.json", ".mcp.json"}):
                        for name, config in servers.items():
                            add("MCP server", name, digest(config), rel)
                hooks = item.get("hooks")
                if isinstance(hooks, dict):
                    for event, entries in hooks.items():
                        if isinstance(entries, list):
                            for entry in entries:
                                if isinstance(entry, dict):
                                    add("hook", event + " [" + str(entry.get("matcher", "*")) + "]",
                                        digest(entry), rel)
                contributes = item.get("contributes")
                if isinstance(contributes, dict):
                    commands = contributes.get("commands", [])
                    if isinstance(commands, list):
                        for c in commands:
                            if isinstance(c, dict):
                                add("slash command", c.get("command", ""), u.name, rel)
                tools = item.get("tools")
                if isinstance(tools, list):
                    for t in tools:
                        if isinstance(t, dict) and isinstance(t.get("name"), str):
                            add("tool", t["name"], u.name, rel)
                for field in ("env", "environment", "settings"):
                    values = item.get(field)
                    if isinstance(values, dict):
                        for k, v in values.items():
                            add("setting" if field == "settings" else "environment variable", k, digest(v), rel)
                for k, v in item.items():
                    if k.lower() in {"port", "listen_port", "server_port"} and str(v).isdigit():
                        add("port", str(v), u.name, rel)
                if base in {"settings.json", "settings.local.json"} and not trail:
                    for k, v in item.items():
                        if k not in {"hooks", "env", "mcpServers"}:
                            add("setting", k, digest(v), rel)
                if base == "package.json" and not trail:
                    for field in ("dependencies", "peerDependencies"):
                        deps = item.get(field, {})
                        if isinstance(deps, dict):
                            for k, v in deps.items():
                                add("dependency", "npm:" + k, v, rel)

        toml_section = ""
        for num, raw in enumerate(text.splitlines(), 1):
            line = raw[:4000]
            loc = rel + ":" + str(num)
            if p.suffix.lower() == ".toml":
                section = re.match(r"\s*\[([^\]]+)\]", line)
                if section:
                    toml_section = section.group(1)
                    m = re.fullmatch(r"mcp_servers\.([^.\]]+)", toml_section)
                    if m:
                        add("MCP server", m.group(1).strip("\"'"), u.name, loc)
                else:
                    assignment = re.match(r"\s*([\w.-]+)\s*=\s*(.+)", line)
                    if assignment:
                        k, v = assignment.groups()
                        kind = "environment variable" if toml_section.endswith(".env") else "setting"
                        add(kind, (toml_section + "." if toml_section else "") + k, digest(v.strip()), loc)

            for m in re.finditer(r"""(?:@\w+\.tool|@tool)\s*\(\s*(?:name\s*=\s*)?["']([\w.-]+)["']|\b(?:register_tool|registerTool)\s*\(\s*["']([\w.-]+)["']""", line):
                add("tool", m.group(1) or m.group(2), u.name, loc)
            for m in re.finditer(r"(?i)\b(?:slash command|command alias)\s*[:=]?\s*\u0060(/[\w:-]+)\u0060", line):
                add("slash command", m.group(1), u.name, loc)

            env_patterns = [
                r"""^\s*export\s+([A-Z][A-Z0-9_]*)\s*=\s*["']?([^\s"']*)""",
                r"""os\.environ\[\s*["']([A-Z][A-Z0-9_]*)["']\s*\]\s*=\s*["']([^"']*)["']""",
                r"""process\.env\.([A-Z][A-Z0-9_]*)\s*=\s*["']([^"']*)["']""",
                r"""os\.putenv\(\s*["']([A-Z][A-Z0-9_]*)["']\s*,\s*["']([^"']*)["']""",
            ]
            for pattern in env_patterns:
                for m in re.finditer(pattern, line):
                    add("environment variable", m.group(1), digest(m.group(2)), loc)
            for m in re.finditer(r"""(?i)\b(?:set|sets|configure)\s+(?:the\s+)?(?:setting\s+)?\u0060?([a-z][\w.-]*_[\w.-]+)\u0060?\s*(?:=|to)\s*\u0060?["']?([\w.-]+)""", line):
                add("setting", m.group(1), digest(m.group(2)), loc)
            for m in re.finditer(r"(?i)\b(?:listen\w*|serv\w*|bind\w*|start\w*)\b[^\n]{0,50}?\bport\s*[:=]?\s*\u0060?(\d{2,5})\b", line):
                add("port", m.group(1), u.name, loc)
            for m in re.finditer(r"""(?:\.listen|\.bind)\s*\(\s*(?:\(\s*["'][^"']+["']\s*,\s*)?(\d{2,5})\b""", line):
                add("port", m.group(1), u.name, loc)
            m = re.search(r"(?i)\b(?:write|writes|overwrite|overwrites|save|saves|append|appends)\b[^\n\u0060]{0,65}\u0060([^\u0060\n]{3,160})\u0060", line)
            if m:
                prefix = line[max(0, m.start()-25):m.start()]
                value = m.group(1)
                if ("/" in value or "\\" in value or re.search(r"\.[A-Za-z0-9]{1,5}$", value)) and not re.search(
                        r"(?i)\b(?:never|don't|do not|not)\b", prefix):
                    add("file path", value, u.name, loc)
            if fnmatch.fnmatch(base, "requirements*.txt"):
                m = re.match(r"\s*([A-Za-z0-9_.-]+)(?:\[[^\]]+\])?\s*((?:==|>=|<=|~=|!=|>|<)[^;#]*)", line)
                if m:
                    add("dependency", "python:" + re.sub(r"[-_.]+", "-", m.group(1).lower()), m.group(2).strip(), loc)
            if base == "package.swift":
                for m in re.finditer(r"""\.package\s*\(\s*url:\s*["']([^"']+)["']\s*,\s*([^\)]+)\)""", line):
                    add("dependency", "swift:" + m.group(1), m.group(2).strip(), loc)
            if base == "pyproject.toml":
                for m in re.finditer(r"""["']([A-Za-z0-9_.-]+)((?:==|>=|<=|~=|>|<)[^"'\s]+)["']""", line):
                    add("dependency", "python:" + re.sub(r"[-_.]+", "-", m.group(1).lower()), m.group(2), loc)
    result = defaultdict(list)
    for kind, key, value, loc in dict.fromkeys(rows):
        result[(kind, key)].append((value, loc))
    return result


def ranges(spec):
    # Return lists of bounds; None means the requirement cannot be interpreted.
    s = str(spec).strip()
    if s in {"", "*", "latest"}:
        return [(None, None)]
    token = re.compile(r"(===|==|>=|<=|~=|>|<|=|\^|~>|~|from:|exact:)?\s*v?(\d+(?:\.\d+){0,2})")
    answer = []
    for alt in s.split("||"):
        alt = alt.strip()
        matches = list(token.finditer(alt))
        if not matches or token.sub("", alt).strip(" ,"):
            return None
        low = high = None

        def lower(n, inclusive=True):
            nonlocal low
            v = (n, inclusive)
            if low is None or v[0] > low[0] or (v[0] == low[0] and not inclusive):
                low = v

        def upper(n, inclusive=False):
            nonlocal high
            v = (n, inclusive)
            if high is None or v[0] < high[0] or (v[0] == high[0] and not inclusive):
                high = v

        for m in matches:
            op, raw = m.groups()
            bits = [int(x) for x in raw.split(".")]
            v = tuple(bits + [0] * (3-len(bits)))
            if op in {">=", ">"}:
                lower(v, op == ">=")
            elif op in {"<=", "<"}:
                upper(v, op == "<=")
            elif op in {"^", "~", "~>", "~=", "from:"}:
                lower(v)
                if op == "^":
                    if v[0] or len(bits) == 1:
                        end = (v[0]+1, 0, 0)
                    elif v[1] or len(bits) == 2:
                        end = (0, v[1]+1, 0)
                    else:
                        end = (0, 0, v[2]+1)
                elif op == "~=" and len(bits) == 2:
                    end = (v[0]+1, 0, 0)
                else:
                    end = (v[0], v[1]+1, 0)
                upper(end)
            else:
                lower(v)
                upper(v, True)
        answer.append((low, high))
    return answer


def dependency_conflict(a, b):
    if a == b:
        return False
    aa, bb = ranges(a), ranges(b)
    if aa is None or bb is None:
        return None
    for al, ah in aa:
        for bl, bh in bb:
            lows = [x for x in (al, bl) if x is not None]
            highs = [x for x in (ah, bh) if x is not None]
            lo = max(lows, key=lambda x: (x[0], not x[1])) if lows else None
            hi = min(highs, key=lambda x: (x[0], x[1])) if highs else None
            if lo is None or hi is None or lo[0] < hi[0] or (lo[0] == hi[0] and lo[1] and hi[1]):
                return False
    return True


def directions(u):
    out = defaultdict(set)
    fence = False
    for line in u.body.splitlines():
        if line.lstrip().startswith(("\u0060" * 3, "~~~")):
            fence = not fence
            continue
        if fence:
            continue
        for sentence in re.split(r"(?<=[.!?])\s+|;\s*", line[:4000]):
            s = re.sub(r"^(?:[-*+]\s+|\d+[.)]\s*)", "", sentence.strip().lower())
            for topic, pattern in TOPICS:
                m = re.search(pattern, s[:250])
                if not m:
                    continue
                before = s[:m.start()]
                if not re.fullmatch(r"(?:(?:always|never|please|must|should|do|don't|dont|not|avoid|you|we|to)\s*)*", before):
                    continue
                negative = bool(re.search(r"\b(?:never|don't|dont|not|avoid)\b", before))
                out[topic].add("avoid" if negative else "do")
    return out


def catalogue_load(path=None):
    here = Path(__file__).resolve().parent
    paths = [Path(os.path.expanduser(path))] if path else [
        here / "known_skills.json", here.parent / "skill-clash-guard" / "known_skills.json"]
    for p in paths:
        if p.is_file() and not p.is_symlink():
            data = json.loads(read_file(p).decode("utf-8"))
            return data["skills"] if isinstance(data, dict) else data
    if path:
        raise ValueError("Catalogue does not exist")
    return []


def clashes_between(units, candidates=None, catalogue=()): 
    targets = units if candidates is None else candidates
    pairs = []
    if candidates is None:
        pairs = [(a, b) for i, a in enumerate(units) for b in units[i+1:]]
    else:
        pairs = [(a, b) for a in candidates for b in units if a is not b]
        pairs += [(a, b) for i, a in enumerate(candidates) for b in candidates[i+1:]]

    output = []
    seen = set()
    rc, dc = {}, {}

    def res(u):
        if id(u) not in rc:
            rc[id(u)] = settings_resources(u)
        return rc[id(u)]

    def dirs(u):
        if id(u) not in dc:
            dc[id(u)] = directions(u)
        return dc[id(u)]

    def add(a, b, kind, detail, severity="Caution", where=""):
        separate = bool(a.platform and b.platform and a.platform != b.platform)
        key = tuple(sorted((a.label, b.label))) + (kind, detail)
        if key in seen:
            return
        seen.add(key)
        output.append(dict(severity="Info" if separate else severity, type=kind,
                           first=a.label, second=b.label, detail=detail, locations=where,
                           separate_assistants=separate))

    def compare(a, b, known=False):
        same = a.name.casefold() == b.name.casefold()
        if not known:
            if a.files and a.files == b.files:
                if not (a.platform and b.platform and a.platform != b.platform):
                    add(a, b, "duplicate", "Identical copies are active in the same environment")
                return
            if same:
                add(a, b, "name", "Same component name with different contents: " + clean(a.name))

        overlap = False
        if not (known and same):
            score, count = similar(a.description, b.description)
            if count >= 3 and score >= 0.36:
                add(a, b, "overlapping triggers", "Description similarity is %d%%; compare when each one activates" % round(score*100))
                overlap = True

        general = any(re.search(r"\b(?:every|all|any)\s+(?:[\w-]+\s+){0,2}(?:projects?|sessions?|runs?)\b",
                                x.description, I) for x in (a, b))
        ad, bd = dirs(a), dirs(b)
        desc_score, desc_count = similar(a.description, b.description)
        if overlap or same or general or (desc_count >= 2 and desc_score >= .2):
            for topic in sorted(set(ad) & set(bd)):
                if ad[topic] != bd[topic] and len(ad[topic]) == len(bd[topic]) == 1:
                    add(a, b, "contradicting instructions",
                        "Opposite directions about %s: first=%s, second=%s" % (
                            topic, next(iter(ad[topic])), next(iter(bd[topic]))))
        if known:
            return overlap
        ar, br = res(a), res(b)
        for kind, key in sorted(set(ar) & set(br)):
            av, bv = ar[(kind, key)], br[(kind, key)]
            aa, bb = {v for v, _ in av}, {v for v, _ in bv}
            detail = "Both declare %s '%s'" % (kind, clean(key))
            if kind in {"MCP server", "environment variable", "setting"}:
                if len(aa | bb) == 1:
                    continue
                detail += " with different values"
            elif kind == "dependency":
                states = [dependency_conflict(x, y) for x in aa for y in bb]
                if not any(s is not False for s in states):
                    continue
                detail = "Dependency %s requires %s and %s%s" % (
                    clean(key), clean(", ".join(sorted(aa))), clean(", ".join(sorted(bb))),
                    " (incompatible)" if True in states else " (check compatibility)")
            add(a, b, kind, detail, where=clean(av[0][1] + " ; " + bv[0][1]))
        return overlap

    for a, b in pairs:
        compare(a, b)

    for a in targets:
        for entry in catalogue:
            b = Unit(Path("<pack>") / entry["name"], "")
            b.label = "pack catalogue: " + entry["name"]
            aliases = {entry["name"]} | set(entry.get("aliases", []))
            same = a.name in aliases
            b.name = a.name if same else entry["name"]
            b.description = entry["description"]
            b.body = "\n".join(entry.get("rules", []))
            reported = compare(a, b, known=True)
            if same or reported:
                continue
            text = words(a.name + " " + a.description)
            for trigger in entry.get("triggers", []):
                needed = words(trigger)
                if needed and needed <= text:
                    add(a, b, "overlapping triggers",
                        "Matches known trigger '%s' for %s" % (clean(trigger), b.name))
                    break
    return output


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("paths", nargs="*", help="Components, configuration files or collections")
    p.add_argument("--candidate", action="append", default=[], help="New component to compare; repeatable")
    p.add_argument("--clashes", action="store_true", help="Include clash detection")
    p.add_argument("--clashes-only", action="store_true", help="Only detect clashes")
    p.add_argument("--catalogue", help="Known-skill JSON catalogue")
    p.add_argument("--no-catalogue", action="store_true")
    p.add_argument("--single", action="store_true", help="Treat each path as one component")
    p.add_argument("--allow-host", action="append", default=[], help="Additional user-approved exact hostname")
    p.add_argument("--shipping", action="store_true", help="Require a declared permissive licence")
    p.add_argument("--json", action="store_true")
    p.add_argument("--limit", type=int, default=20, help="Findings per component; 0 shows all")
    args = p.parse_args(argv)
    if not args.paths and not args.candidate:
        p.error("provide a path or --candidate")
    try:
        units = [u for raw in args.paths for u in discover(raw, args.single)]
        candidates = [u for raw in args.candidate for u in discover(raw, True)]
        all_units = units + candidates
        if not args.clashes_only:
            for u in all_units:
                scan(u, args.allow_host, args.shipping)
        clashes = []
        if args.clashes or args.clashes_only:
            cat = [] if args.no_catalogue else catalogue_load(args.catalogue)
            clashes = clashes_between(units, candidates if args.candidate else None, cat)
    except (OSError, ValueError, KeyError, TypeError) as e:
        print("Scan failed: " + clean(e), file=sys.stderr)
        return 3
    verdict = max((u.verdict for u in all_units), key=lambda x: LEVEL[x], default="Safe")
    if args.json:
        print(json.dumps({
            "verdict": None if args.clashes_only else verdict,
            "components": [] if args.clashes_only else [
                dict(path=u.label, name=u.name, verdict=u.verdict,
                     files_scanned=len(u.files), findings=u.findings) for u in all_units],
            "clashes": clashes}, indent=2, ensure_ascii=True))
    else:
        if not args.clashes_only:
            for u in all_units:
                print("%s: %s" % (u.verdict, clean(u.label)))
                fs = sorted(u.findings, key=lambda f: (-LEVEL[f["severity"]], f["file"], f["line"], f["category"]))
                shown = fs if args.limit <= 0 else fs[:args.limit]
                for f in shown:
                    print("  [%s] %s - %s (%s)" % (
                        f["severity"], clean(f["category"]), clean(f["reason"]),
                        clean(f["file"]) + (":" + str(f["line"]) if f["line"] else "")))
                if len(shown) < len(fs):
                    print("  %d more findings; use --limit 0 or --json." % (len(fs)-len(shown)))
                if not fs:
                    print("  No red flags found by the automated checks.")
            print("Overall verdict: " + verdict)
        if args.clashes or args.clashes_only:
            print("Possible clashes: %d" % len(clashes))
            for c in clashes:
                print("  [%s] %s: %s <-> %s - %s%s%s" % (
                    c["severity"], c["type"], clean(c["first"]), clean(c["second"]),
                    clean(c["detail"]), " (" + c["locations"] + ")" if c["locations"] else "",
                    " [separate assistants]" if c["separate_assistants"] else ""))
    if args.clashes_only:
        return 0
    return LEVEL[verdict]


if __name__ == "__main__":
    sys.exit(main())

