---
name: build-naming
description: Use before building, packaging, exporting or opening "the app" or "the game", and whenever a project has more than one build on disk. Keeps the current build under a clean name, renames older standalone copies with date and version, records everything in a local current-builds registry, and resolves "open the app" through that list so agents never pick the wrong copy.
---

# Build naming

The newest build of a product keeps a clean name, like `Stick Parkour.app`.
Older standalone copies are renamed and filed, never deleted. Build outputs
inside a repo stay where the scripts put them. A local registry records which
copy is current, so a request to open or test "the app" always resolves to
one path and version.

## Config (optional)
Read `config.local.yml` next to this file if it exists (copy
`config.example.yml`). Keys: `registry_path`, `older_builds_dir`,
`current_apps_dir`, `date_format`, `protected`. Defaults:

- `registry_path`: `~/Developer/current-builds.json`
- `older_builds_dir`: `~/Developer/Older builds`
- `current_apps_dir`: `~/Applications`
- `date_format`: `D Mon YYYY` (example: `5 Dec 2026`)

Paths may use `~`. Do not put secrets in the registry or in this config.

## Before you build
1. Read the registry (create it from the schema below if it is missing).
2. Look up the product. If it is not there yet, add it, and scan for existing
   copies (see "How to scan") before you write a new one.
3. Note the current path, version, build number, branch and kind.
4. If you are about to write a standalone copy whose clean name is already
   taken, plan the rename of the previous standalone first (see After a
   successful build). Do not leave two copies with the same name, even briefly.
5. Say in your working notes which path you will write, and which existing
   copy will be filed as old.

## After a successful build
Do this only after the new build exists and has been checked enough to trust.

1. **Repo build outputs** (paths under `build/`, `dist/`, `app-out/`,
   `DerivedData/`, `Build/Products/`, `test-output/`, or any path a project
   script already writes to): leave them in place. Record them under
   `repo_builds` in the registry. Do not rename or move them.
2. **Standalone current:** if this build is the one people should open, give
   it the clean product name in `current_apps_dir` (or the current path
   already in the registry), for example `Stick Parkour.app`. Prefer copying
   with `ditto` (or an equivalent whole-bundle copy) from the repo output,
   so the repo copy stays put.
3. **Previous standalone:** rename it to:

   `<App> (old · <date> · v<ver>).app`

   then move the renamed bundle into `older_builds_dir/<App>/`. Use the
   previous copy's own version and its modification date. Examples:
   `Stick Parkour (old · 3 Dec 2026 · v1.3).app`.
4. **Same-version rebuilds:** if the version string is unchanged, add the
   build number, and if that is also unchanged, a short commit hash:

   `<App> (old · 5 Dec 2026 · v1.3 · b14).app`
   `<App> (old · 5 Dec 2026 · v1.3 · b14 · 31c3577).app`
5. **Name collisions:** never give two copies the same filename. If the
   target name exists, append ` · HH.MM` (local time) or the next unused
   suffix. Do not overwrite.
6. Update the registry: point `current` at the clean-named copy, append the
   filed copy to `older`, and record the repo output you left in place.
   Set `updated` to now, with a timezone offset.
7. Report the new current path and version, and what was filed as old.

If a step cannot be done safely, stop, leave the disk as it is, and say why.

## When asked to open or test "the app"
Resolve it through the registry, not by searching for a name. If the
registry is missing or has no entry, say so, scan as in "How to scan"
below, then ask before launching. Answer in this form:

```
Current <Product>: <clean name>  v<ver> (build <build>)
Path: <path>
Branch: <branch>  (<repo root or "standalone">)
Kind: standalone | repo build (left in place) | shipping
Older standalone copies: <n>, in <older_builds_dir>/<App>/
Repo builds on disk: <n> (not moved)
Note: <one line if the standalone is behind a newer repo build, or "none">
```

Then open or test that path. If you used a different copy, say so first.


## How to scan (registry missing, or "which build is current?")
Say that the registry is missing or has no entry. Then scan. Do not create
the registry, rename, move or copy anything until the user agrees.

1. Check `registry_path` first (`~/Developer/current-builds.json` by default).
2. Look in `current_apps_dir` (default `~/Applications`) and in
   `/Applications`. Recurse into subfolders. People often keep apps in a
   company or group folder, for example `~/Applications/Neech Media/`. A
   top-level glob such as `~/Applications/*Parkour*` will miss
   `~/Applications/Neech Media/Stick Parkour.app`. Search recursively for
   `*.app` (for example `**/*.app/Contents/Info.plist`), or list each
   subfolder. Do not stop at the top of `current_apps_dir`.
3. Look in `older_builds_dir`.
4. Look in the product's repo folders for build outputs (`build/`, `dist/`,
   `app-out/`, `DerivedData/`, `Build/Products/`, `test-output/`, and the
   like). Leave those in place.
5. For each `.app`, read its `Info.plist` for `CFBundleShortVersionString`,
   `CFBundleVersion` and the bundle id, and note the bundle's modification
   date. Do not go by the filename alone.
6. Report every copy, give the current-build answer (template above), list
   the rename-and-file plan, and ask before renaming, moving, or writing
   the registry.

## Edge cases
- **Running app.** Never rename, move or overwrite a bundle that is running,
  or that another session has open. Record the planned rename as deferred
  until it quits, and say so.
- **Signed or notarised bundles.** Rename or move the whole `.app` only.
  Never change files inside it, never strip a signature, never re-sign
  unless the user asked. A move can make Gatekeeper ask again; mention that
  for shipping builds. If a signed shipping build and a newer unsigned dev
  build both exist, do not demote the shipping copy until the user says so.
- **Repo build outputs.** Leave them. Scripts and CI often depend on those
  exact paths. The registry is how agents find them.
- **Worktrees.** A worktree folder is not a standalone app. Do not rename
  worktree directories to `(old · …)`. Record them under `sources`. Builds
  inside a worktree are repo build outputs: leave them, record them.
- **Multiple branches.** The current app is the one the registry names, not
  "whatever is on main" and not "whatever file is newest" if the user has
  picked a branch. Record `current.branch`. If two lines are both active
  (for example a store branch and an overhaul branch), give them distinct
  product keys or a `line` field, and never let one steal the other's clean
  name.
- **Same-version rebuilds.** See the naming rule above. Use
  `CFBundleVersion` / build number first, then a short commit.
- **Games with a build per platform.** One product, several currents. Use
  `platforms` (`mac`, `ios`, `android`, `windows`, and so on). A Mac app and
  an iOS export can both be current. Keep the platform in the clean name
  (`Stick Parkour iOS.app`) or in a platform subfolder of
  `current_apps_dir`. File older copies per platform, not into one heap.
- **Never rename inside a `.app`.** Do not rename `Contents`, the executable,
  frameworks, plug-ins or anything else under the bundle. The wrapper's
  filename is the only name this skill changes. A stale internal display
  name is a source change, not a rename.
- **Never break launch scripts.** Do not move a path that `run.sh`, a
  Makefile, an Xcode scheme or a packaged script already calls. Update the
  registry instead, and mention any script that still points at an older
  standalone so a person can decide.
- **Protected / do-not-touch.** Paths in `protected`, plus anything the
  brief marked do-not-touch, are listed in the registry and never renamed
  or moved.
- **Aliases and shortcuts.** If the clean name is already a Finder alias to
  the live app, leave the alias. Do not replace it with a copy, and do not
  rename the live target.

## Registry schema
JSON object. `version` is the schema version (currently `1`).

```json
{
  "version": 1,
  "updated": "2026-12-05T09:00:00+08:00",
  "older_builds_dir": "~/Developer/Older builds",
  "current_apps_dir": "~/Applications",
  "products": {
    "Stick Parkour": {
      "clean_name": "Stick Parkour",
      "line": "overhaul",
      "current": {
        "path": "~/Applications/Stick Parkour.app",
        "version": "0.7.0",
        "build": "11",
        "branch": "overhaul-2026-11-30",
        "kind": "standalone",
        "bundle_id": "com.example.stickparkour",
        "updated": "2026-12-05T03:26:00+08:00"
      },
      "platforms": {
        "mac": { "path": "~/Applications/Stick Parkour.app", "version": "0.7.0", "build": "11" }
      },
      "sources": [
        {
          "path": "~/Developer/stick-parkour-overhaul",
          "branch": "overhaul-2026-11-30",
          "role": "active"
        }
      ],
      "repo_builds": [
        {
          "path": "~/Developer/stick-parkour-overhaul/build/StickParkour.app",
          "version": "0.7.0",
          "build": "11",
          "branch": "overhaul-2026-11-30",
          "kind": "repo_build"
        }
      ],
      "older": [
        {
          "path": "~/Developer/Older builds/Stick Parkour/Stick Parkour (old · 1 Dec 2026 · v0.6.0).app",
          "version": "0.6.0",
          "build": "10",
          "named_on": "2026-12-05"
        }
      ]
    }
  }
}
```

Create missing folders (`older_builds_dir/<App>/`, `current_apps_dir`) only
when you are about to file or install a standalone copy. Use `kind` values
`standalone`, `repo_build`, `shipping` or `alias`. Use `sources[].role`
values such as `active`, `store-line` or `worktree`.

## Checklist
- [ ] Read the registry (or created it) before building or opening.
- [ ] New standalone uses the clean product name, and only one copy has it.
- [ ] Previous standalone renamed with date and version, filed under Older builds.
- [ ] Same-version rebuilds include build number or short commit.
- [ ] Repo outputs and worktrees left in place and recorded.
- [ ] Running, protected, shipping-signed and aliased apps not moved.
- [ ] Nothing deleted; no overwrite; nothing renamed inside a `.app`.
- [ ] Registry updated; "which one is current?" answer given with path and version.

## Autonomy (optional)
Read `autonomy.build-naming` (else `autonomy.default`) from
`open-skills.local.yml` in your skills folder; an `autonomy:` key in this
folder's `config.local.yml` wins. Missing means `ask`.
- `ask`: do the task, and ask before renaming, moving or creating folders.
- `suggest`: do the task, and list the rename-and-file plan in the summary
  without making it.
- `act`: after a successful build, copy the new standalone, rename and file
  the previous unsigned standalone, and update the registry, then say what
  you did. Still ask before touching a running app, a signed shipping
  build, a protected path, or anything you would delete.
- At every level: never push, delete, send, spend, publish or skip an
  approval on your own. Those always ask.
