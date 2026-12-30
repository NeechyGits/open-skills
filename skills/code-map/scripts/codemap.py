#!/usr/bin/env python3
"""Local, code-only Graphify code map for ONE explicitly chosen project folder.

  codemap.py refresh --root DIR [--out DIR] [--only SUBDIR ...] [--exclude GLOB ...] [--graphify PATH] [--dry-run]
  codemap.py query   --map FILE [--root DIR] "what the task is about" [--files 8]

refresh  copies only plain code files (no hidden, private, secret-looking, test, fixture, doc, state, vendor or build
         files; no symlinks) into a mirror OUTSIDE the project, runs `graphify extract --code-only --no-cluster` on
         that mirror with no AI backend, no API keys in its environment and (on macOS) the network denied, then
         writes <out>/code-map.json: the graph plus which files were included (with sha256) and why others
         were left out. Nothing is installed, watched, uploaded or sent to a model. Run it by hand when you want a
         fresh map.
query    ranks files for a task from symbol/file names plus at most two graph hops (deterministic, local) and prints
         file:line pointers only - no source text. Files changed since the map was built are marked.
Exit codes: 0 ok, 2 bad request (refused folder etc.), 3 Graphify unavailable, 4 Graphify failed / bad output.
"""
import argparse, fnmatch, hashlib, json, os, re, shutil, subprocess, sys, time

FORMAT = "code-map/1"
CODE_EXT = re.compile(r"\.(?:js|jsx|mjs|cjs|ts|tsx|py|rb|go|rs|java|kt|swift|c|h|cc|cpp|hpp|cs|php|vue|svelte|html)$", re.I)
SKIP_DIRS = {"node_modules", "vendor", "dist", "build", "out", "target", "coverage", "venv", "env", "__pycache__", "site-packages",
             "seed", "fixture", "fixtures", "test", "tests", "spec", "docs", "doc", "media", "assets", "pilot", "baseline", "logs", "tmp"}
SKIP_DIR_RX = re.compile(r"^(?:state|profile)(?:[-_].*)?$", re.I)
TESTISH = re.compile(r"^(?:test_.*|.*_test\.\w+|.*\.(?:test|spec)\.\w+|smoke\d*\.js|conftest\.py)$", re.I)
SECRETISH = re.compile(r"(secret|token|credential|password|passwd|private[-_]?key|\.env|apikey|api[-_]key|keychain|personal)", re.I)
MAX_FILES, MAX_FILE_BYTES, MAX_TOTAL_BYTES = 1500, 512_000, 20_000_000
MAX_CONTEXT_FILES = 8
STOP = set("the and for with from into that this what where when how why your you are can use all any one only code file files map project task implement change update add make build test should would across relevant context architecture source".split())


def die(code, msg):
    print(f"codemap: {msg}", file=sys.stderr); sys.exit(code)


def real(p):
    return os.path.realpath(os.path.expanduser(p))


def inside(child, parent):
    # Works with "/" on macOS/Linux and "\\" on Windows (and ignores case on Windows).
    child, parent = os.path.normcase(child), os.path.normcase(parent)
    try:
        return os.path.commonpath([child, parent]) == parent
    except ValueError:  # different drives on Windows
        return False


def rel_posix(path, root):
    # Store paths with "/" on every OS, so maps and Graphify output use the same names.
    return os.path.relpath(path, root).replace(os.sep, "/")


def check_root(root):
    r = real(root); home = real("~")
    if not os.path.isdir(r): die(2, f"not a folder: {root}")
    if os.path.dirname(r) == r or inside(home, r): die(2, "refused: choose one project folder, not your home folder or a folder above it")
    sysdirs = ["/System", "/Library", "/Applications", "/usr", "/bin", "/sbin", "/private/etc", "/Volumes"]
    if os.name == "nt":
        sysdirs = [os.environ.get(k) for k in ("SystemRoot", "ProgramFiles", "ProgramFiles(x86)", "ProgramData")]
        sysdirs = [os.path.realpath(d) for d in sysdirs if d]
    for sysdir in sysdirs:
        if inside(r, sysdir) and not inside(r, home): die(2, f"refused: {r} is a system folder")
    for private in ("Library/Keychains", "Library/Mail", "Library/Messages", "Library/Mobile Documents", ".ssh", ".gnupg", "Pictures", "Movies", "Music"):
        if inside(r, os.path.join(home, private)): die(2, f"refused: {r} is private user data, not a code project")
    return r


def default_out(root):
    tag = re.sub(r"[^A-Za-z0-9_-]", "-", os.path.basename(root))[:40] or "project"
    return os.path.join(real("~/.cache/code-map"), f"{tag}-{hashlib.sha256(root.encode()).hexdigest()[:10]}")


def select(root, only=(), exclude=()):
    """Return (included [(rel, bytes, sha256)], omitted {reason: count}, examples {reason: [rel..]}). Never follows links."""
    inc, omitted, examples = [], {}, {}
    def skip(reason, rel):
        omitted[reason] = omitted.get(reason, 0) + 1; ex = examples.setdefault(reason, [])
        if len(ex) < 5: ex.append(rel)
    starts = [os.path.join(root, o.strip("/\\")) for o in only] or [root]
    for s in starts:
        rs = real(s)
        if not inside(rs, root) or not os.path.isdir(rs) or os.path.islink(s): die(2, f"--only {s} is not a real folder inside the project")
    total = 0
    for start in starts:
        for dp, dns, fns in os.walk(start, followlinks=False):
            keep = []
            for d in sorted(dns):
                rel = rel_posix(os.path.join(dp, d), root)
                if d.startswith("."): skip("hidden", rel + "/")
                elif os.path.islink(os.path.join(dp, d)): skip("link", rel + "/")
                elif d.lower() in SKIP_DIRS or SKIP_DIR_RX.match(d): skip("not product code (tests, fixtures, docs, state, vendor, build…)", rel + "/")
                elif any(fnmatch.fnmatch(rel, g) or fnmatch.fnmatch(rel + "/", g) for g in exclude): skip("excluded by you", rel + "/")
                else: keep.append(d)
            dns[:] = keep
            for fn in sorted(fns):
                fp = os.path.join(dp, fn); rel = rel_posix(fp, root)
                if fn.startswith("."): skip("hidden", rel); continue
                if os.path.islink(fp): skip("link", rel); continue
                if not CODE_EXT.search(fn): skip("not a code file", rel); continue
                if SECRETISH.search(fn): skip("private or secret-looking name", rel); continue
                if TESTISH.match(fn): skip("not product code (tests, fixtures, docs, state, vendor, build…)", rel); continue
                if fn.endswith((".min.js", ".bundle.js")): skip("minified or bundled", rel); continue
                if any(fnmatch.fnmatch(rel, g) for g in exclude): skip("excluded by you", rel); continue
                sz = os.path.getsize(fp)
                if sz > MAX_FILE_BYTES: skip("larger than 512 KB", rel); continue
                if len(inc) >= MAX_FILES or total + sz > MAX_TOTAL_BYTES: die(2, f"refused: more than {MAX_FILES} code files or {MAX_TOTAL_BYTES // 1_000_000} MB; choose a narrower folder with --only")
                data = open(fp, "rb").read(); total += sz
                inc.append((rel, sz, hashlib.sha256(data).hexdigest()))
    return inc, omitted, examples


def find_graphify(explicit):
    for c in [explicit, os.environ.get("GRAPHIFY_BIN"), shutil.which("graphify")]:
        # Windows has no executable bit; being found on PATH is enough there.
        if c and os.path.isfile(c) and (os.name == "nt" or os.access(c, os.X_OK)): return c
    return None


def clean_env():
    keep = {k: os.environ[k] for k in ("PATH", "HOME", "LANG", "LC_ALL", "TMPDIR", "USER",
                                       "USERPROFILE", "SYSTEMROOT", "SYSTEMDRIVE", "PATHEXT", "COMSPEC", "TEMP", "TMP") if k in os.environ}
    keep.update(GRAPHIFY_BACKEND="none", GRAPHIFY_QUERY_LOG_DISABLE="1", NO_COLOR="1")
    return keep  # no *_API_KEY / provider variables reach Graphify


def run_graphify(gbin, corpus, outdir):
    cmd = [gbin, "extract", corpus, "--code-only", "--no-cluster", "--out", outdir]
    sb = shutil.which("sandbox-exec") if sys.platform == "darwin" else None
    full = ([sb, "-p", "(version 1)(allow default)(deny network*)"] if sb else []) + cmd
    r = subprocess.run(full, env=clean_env(), cwd=outdir, capture_output=True, text=True, timeout=600)
    return r, cmd, bool(sb)


def graphify_version(gbin):
    try:
        r = subprocess.run([gbin, "--version"], env=clean_env(), capture_output=True, text=True, timeout=30)
        m = re.search(r"\d+\.\d+\.\d+", r.stdout + r.stderr); return m.group(0) if m else "unknown"
    except Exception: return "unknown"


def validate(graph, included):
    if not isinstance(graph, dict) or not isinstance(graph.get("nodes"), list) or not isinstance(graph.get("edges"), list): die(4, "Graphify output has no nodes/edges lists")
    # Graphify sets multigraph only when some symbol pair has several relationships; False must then really have none
    if not isinstance(graph.get("multigraph"), bool): die(4, "Graphify output has no multigraph flag; refusing (cannot tell whether relationships were merged)")
    if graph["multigraph"] is False:
        pairs = [(e.get("source"), e.get("target")) for e in graph["edges"] if isinstance(e, dict)]
        if len(pairs) != len(set(pairs)): die(4, "Graphify output says it is not a multigraph but lists parallel relationships; refusing (inconsistent)")
    if graph.get("input_tokens") or graph.get("output_tokens"): die(4, "Graphify reports model tokens; a code-only map must use none")
    paths = {p for p, _, _ in included}
    for n in graph["nodes"]:
        sf = n.get("source_file")
        if sf and (sf.startswith("/") or ".." in sf.split("/") or sf not in paths): die(4, f"Graphify output names a file outside the selection: {sf!r}")


def refresh(a):
    root = check_root(a.root); out = real(a.out) if a.out else default_out(root)
    if inside(out, root) or inside(root, out): die(2, "refused: the output folder must be outside the project folder (and not contain it)")
    included, omitted, examples = select(root, a.only or (), a.exclude or ())
    if not included: die(2, "no code files left after the safety filters")
    print(f"codemap: {len(included)} code files selected from {root}; omitted: " + (", ".join(f"{v} {k}" for k, v in sorted(omitted.items())) or "none"))
    if a.dry_run:
        for p, sz, _ in included: print(f"  {p}  ({sz} bytes)")
        return
    gbin = find_graphify(a.graphify)
    if not gbin: die(3, "Graphify is not available (set GRAPHIFY_BIN or pass --graphify). Nothing was changed; work without a code map.")
    marker = os.path.join(out, ".code-map")
    if os.path.exists(out) and os.listdir(out) and not os.path.exists(marker): die(2, f"refused: {out} exists and is not a code-map folder")
    os.makedirs(out, exist_ok=True); open(marker, "w").write(FORMAT + "\n")
    corpus, run = os.path.join(out, "corpus"), os.path.join(out, "run")
    for d in (corpus, run):
        if os.path.isdir(d): shutil.rmtree(d)
    for rel, _, sha in included:
        dst = os.path.join(corpus, rel); os.makedirs(os.path.dirname(dst), exist_ok=True)
        data = open(os.path.join(root, rel), "rb").read()
        if hashlib.sha256(data).hexdigest() != sha: die(4, f"{rel} changed while copying; run again")
        open(dst, "wb").write(data)
    os.makedirs(run)
    t0 = time.time(); r, cmd, sandboxed = run_graphify(gbin, corpus, run)
    gpath = os.path.join(run, "graphify-out", "graph.json")
    if r.returncode != 0 or not os.path.isfile(gpath): die(4, f"graphify failed (exit {r.returncode}): {(r.stderr or r.stdout)[-600:]}")
    graph = json.load(open(gpath)); validate(graph, included)
    doc = {"format": FORMAT, "root": root, "generatedAt": int(time.time() * 1000), "seconds": round(time.time() - t0, 1),
           "graphify": {"version": graphify_version(gbin), "command": ["graphify"] + cmd[1:2] + ["<mirror>"] + cmd[3:5] + ["--out", "<out>/run"],
                        "backend": "none", "networkDenied": sandboxed, "codeOnly": True},
           "selection": {"included": [{"path": p, "bytes": s, "sha256": h} for p, s, h in included], "omitted": omitted, "omittedExamples": examples,
                         "only": list(a.only or []), "exclude": list(a.exclude or []), "note": "curated: files left out are not shown in the map; that does not mean they do not exist"},
           "graph": graph}
    dest = os.path.join(out, "code-map.json"); tmp = dest + ".tmp"
    json.dump(doc, open(tmp, "w")); os.replace(tmp, dest)
    shutil.rmtree(corpus)  # the mirror is only needed while Graphify runs
    print(f"codemap: wrote {dest}  ({len(graph['nodes'])} nodes, {len(graph['edges'])} edges, {doc['seconds']} s, network denied: {sandboxed})")


def load_map(path):
    doc = json.load(open(path))
    if isinstance(doc, dict) and doc.get("format") == FORMAT: return doc, doc["graph"]
    if isinstance(doc, dict) and "format" in doc: die(4, f"unsupported map format {doc.get('format')!r}")
    return {"root": None, "selection": {"included": []}}, doc


def recommend(graph, query, n=MAX_CONTEXT_FILES):
    terms = sorted({w for w in re.findall(r"[a-z0-9_$-]{3,}", query.lower()) if w not in STOP})
    nodes = {x["id"]: x for x in graph["nodes"] if isinstance(x, dict) and x.get("source_file") and x.get("file_type", "code") == "code"}
    score, adj = {}, {}
    for i, x in nodes.items():
        hay = f"{x.get('label', '')} {x['source_file']}".lower(); v = 0
        for w in terms:
            if w in hay: v += 2 if w in x["source_file"].lower() else 1
        if v: score[i] = v
    for e in graph["edges"]:
        s, t = e.get("source"), e.get("target")
        if s in nodes and t in nodes: adj.setdefault(s, []).append(t); adj.setdefault(t, []).append(s)
    seeds = sorted(score.items(), key=lambda kv: (-kv[1], kv[0]))[:24]; seen = {k for k, _ in seeds}; frontier = [k for k, _ in seeds]
    for depth in (1, 2):
        nxt = []
        for i in frontier:
            for o in adj.get(i, []):
                score[o] = score.get(o, 0) + score.get(i, 1) / (depth * 3)
                if o not in seen: seen.add(o); nxt.append(o)
        frontier = nxt
    files = {}
    for i, v in score.items(): files[nodes[i]["source_file"]] = files.get(nodes[i]["source_file"], 0) + v
    ranked = sorted(files.items(), key=lambda kv: (-kv[1], kv[0]))[:n]
    return terms, ranked, nodes, score


def query(a):
    doc, graph = load_map(a.map)
    root = real(a.root) if a.root else doc.get("root")
    terms, ranked, nodes, score = recommend(graph, a.question, max(1, min(MAX_CONTEXT_FILES, a.files)))
    shas = {f["path"]: f["sha256"] for f in doc.get("selection", {}).get("included", [])}
    print(f"terms: {', '.join(terms) or '(none)'}  ·  map built {time.strftime('%Y-%m-%d %H:%M', time.localtime(doc['generatedAt'] / 1000)) if doc.get('generatedAt') else 'at an unknown time'}  ·  root {root or 'unknown'}")
    if not ranked: print("no file or symbol name matched; search the code directly"); return
    for path, v in ranked:
        mark = ""
        if root and path in shas:
            fp = os.path.join(root, path)
            mark = " [missing now]" if not os.path.isfile(fp) else (" [changed since map]" if hashlib.sha256(open(fp, "rb").read()).hexdigest() != shas[path] else "")
        syms = sorted((x for i, x in nodes.items() if x["source_file"] == path and i in score), key=lambda x: (-score[x["id"]], x.get("source_location", "")))[:6]
        print(f"{path}{mark}  (score {round(v, 2)})")
        for x in syms: print(f"    {x.get('source_location', '?'):>6}  {str(x.get('label', ''))[:80]}")
    print("pointers only; open the smallest relevant region of each file. Files not in the map were not indexed (curated), not absent.")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); sub = p.add_subparsers(dest="cmd", required=True)
    r = sub.add_parser("refresh"); r.add_argument("--root", required=True); r.add_argument("--out"); r.add_argument("--only", action="append"); r.add_argument("--exclude", action="append"); r.add_argument("--graphify"); r.add_argument("--dry-run", action="store_true")
    q = sub.add_parser("query"); q.add_argument("--map", required=True); q.add_argument("--root"); q.add_argument("--files", type=int, default=MAX_CONTEXT_FILES); q.add_argument("question")
    a = p.parse_args(); (refresh if a.cmd == "refresh" else query)(a)


if __name__ == "__main__":
    main()
