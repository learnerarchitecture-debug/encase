<p align="center">
  <img src="docs/banner.svg" alt="Encase — precision frames for CAD annotation" width="100%">
</p>

<p align="center">
  <a href="CHANGELOG.md"><img src="https://img.shields.io/badge/build-2026.12.18.1-22c55e?style=for-the-badge&logo=git&logoColor=white" alt="Build 2026.12.18.1"></a>
  <img src="https://img.shields.io/badge/AutoLISP-ready-38bdf8?style=for-the-badge" alt="AutoLISP ready">
  <img src="https://img.shields.io/badge/ZWCAD-2026-0ea5e9?style=for-the-badge" alt="ZWCAD 2026">
  <img src="https://img.shields.io/badge/AutoCAD-2021--2024-f97316?style=for-the-badge" alt="AutoCAD 2021–2024">
  <img src="https://img.shields.io/badge/.NET-4.8-8b5cf6?style=for-the-badge&logo=dotnet&logoColor=white" alt=".NET Framework 4.8">
  <a href="docs/README.md"><img src="https://img.shields.io/badge/docs-explore-14b8a6?style=for-the-badge" alt="Documentation"></a>
  <a href="https://github.com/learnerarchitecture-debug/encase"><img src="https://img.shields.io/badge/source-repository-ec4899?style=for-the-badge&logo=git&logoColor=white" alt="Source repository"></a>
</p>

<p align="center">
  <strong>Sharper annotation. Smarter frames. Zero busywork.</strong><br>
  Encase wraps CAD text and objects in crisp, shape-aware frames that stay perfectly fitted for the life of the drawing.
</p>

---

## ✨ Why Encase?

Encase is a small, focused CAD plugin with a big automation streak. Select text, pick a shape, and the frame keeps itself fitted while you edit. The **AutoLISP edition** goes further: every shape is drawn with its proper native CAD entity, and a full toolkit of smart rules, group frames, object framing, repairs, backgrounds, and built-in updates sits one command away.

> [!IMPORTANT]
> **Validation status**
> - Build **`2026.12.15.2`** passed the full in-CAD self-test in **ZWCAD 2026** and is the validated daily-driver baseline.
> - Build **`2026.12.17.1`** added native entities for all nine shapes, the extended automation suite, the built-in update channel, and the refreshed documentation.
> - Build **`2026.12.18.1`** is the latest AutoLISP build. It adds dynamic manual frame resizing: grip or stretch a frame and Encase rebuilds the canonical shape around the new bounds, keeps the manual size through text edits and auto-fit refreshes, and clears it on explicit restyle. Run `TEXTFRAMERTEST` in a scratch drawing to validate it on your host.
> - The .NET hosts compile against their target reference assemblies, but have not been runtime-tested inside AutoCAD or ZWCAD in this workspace.

<p align="center">
  <img src="docs/gui-preview.png" alt="Encase dialog preview" width="760">
</p>

---

## 🚀 Feature highlights

| | Feature | What it does |
| :---: | --- | --- |
| 🎨 | **Nine shapes, nine native entities** | Straight `LWPOLYLINE` for Rectangle, Chamfer, Tag, and Callout; bulged `LWPOLYLINE` (DXF group 42) for Rounded, Pill, and Cloud; native `ELLIPSE` for Ellipse; native `CIRCLE` for Circle. |
| 📐 | **Auto-fit that listens** | Editing height, contents, position, rotation, or width rebuilds the frame through object reactors. Erasing the text removes the frame automatically. |
| ↔️ | **Manual resize that keeps its shape** | Grip or stretch a frame to resize it: Pill keeps true stadium ends, Rounded stays rounded, Ellipse and Circle keep native geometry, Cloud scallops recompute, and straight shapes stay crisp. Manual size follows text auto-fit and resets on restyle. |
| 🧠 | **Smart auto-frame rules** | Choose a style preset by layer or text-style wildcard whenever new text is created. |
| 👯 | **Group frames** | Wrap several texts in one shared frame. Editing, restyling, removing, or ungrouping keeps the group consistent. |
| 🧰 | **Frame any object** | Put the current style around lines, arcs, circles, polylines, splines, blocks, and more using their bounding boxes. |
| 🪄 | **Copied-frame repair** | `TEXTFRAMECLEAN` pairs orphaned copied frames with their copied owners, repairs broken links, and cleans stale groups. |
| 🖌️ | **Rich styling** | Per-side or absolute padding, double outlines, offset shadows, linetype, true color, transparency, locked layer, solid fill, wipeout mask, pattern hatch, and gradient fill. |
| ⚡ | **Presets & quick apply** | Save named styles, apply them without opening the dialog, set a per-drawing default, and inspect everything with `TEXTFRAMESTATUS` / `TEXTFRAMEDIAG`. |
| 🔄 | **Built-in updates** | Check an update channel at load, stage only a newer validated build, and apply it with an automatic `.bak` backup. |
| 🧪 | **Built-in self-test** | `TEXTFRAMERTEST` exercises geometry, native entities, links, rules, groups, repairs, backgrounds, presets, and update helpers in a scratch drawing. |

---

## 🎭 Nine shapes, nine native entities

The AutoLISP edition gives every shape the CAD entity it deserves.

| # | Shape | Native entity | Geometry notes |
| :-: | --- | --- | --- |
| 0 | **Rectangle** | `LWPOLYLINE` (straight) | Clean four-corner box. |
| 1 | **Rounded rectangle** | `LWPOLYLINE` (bulged) | Quarter-circle bulges on all four corners. |
| 2 | **Chamfered rectangle** | `LWPOLYLINE` (straight) | Eight-vertex cut-corner outline. |
| 3 | **Pill** | `LWPOLYLINE` (bulged) | Full semicircular ends. |
| 4 | **Ellipse** | `ELLIPSE` | Native ellipse center, axes, and ratio; grows to keep the text inside. |
| 5 | **Circle** | `CIRCLE` | Native circle center and radius; grows to keep the text inside. |
| 6 | **Tag** | `LWPOLYLINE` (straight) | Classic label with a clipped corner. |
| 7 | **Cloud** | `LWPOLYLINE` (bulged) | Scalloped revision cloud from semicircular bulges. |
| 8 | **Callout** | `LWPOLYLINE` (straight) | Seven-vertex label with a directional tail. |

> [!NOTE]
> The .NET edition keeps the classic feature set: eight shapes (no Callout), closed `LWPOLYLINE` frames for every shape, and the four core commands (`TEXTFRAME`, `TEXTFRAMEREMOVE`, `TEXTFRAMERELOAD`, `TEXTFRAMERUNLOAD`).

See **[docs/SHAPES.md](docs/SHAPES.md)** for the profile model, bulge math, and fill interactions.

---

## 🧩 Two editions, one XData language

| | AutoLISP edition | .NET edition |
| --- | --- | --- |
| **Files** | `lisp/TextFramer.lsp` + generated `lisp/TextFramer.dcl` | `TextFramer.Core.dll`, `TextFramer.UI.dll`, and `TextFramer.ZWCAD.dll` or `TextFramer.AutoCAD.dll` |
| **Hosts** | ZWCAD / AutoCAD with AutoLISP + ActiveX | ZWCAD 2026, AutoCAD 2021–2024 (x64, .NET Framework 4.8) |
| **Shapes** | Nine, each with its native CAD entity | Classic eight, closed polylines |
| **Core commands** | `TEXTFRAME`, `ENCASE`, `TEXTFRAMEREMOVE`, `TEXTFRAMERELOAD`, `TEXTFRAMERUNLOAD` | Same four (`TEXTFRAME`, `TEXTFRAMEREMOVE`, `TEXTFRAMERELOAD`, `TEXTFRAMERUNLOAD`) |
| **Extended automation** | Smart rules, groups, frame-any-object, copied-frame repair, diagnostics, preset apply, pattern/gradient fill, built-in updates | — |
| **Shared contract** | Same `TEXTFRAMER` XData link format and drawing compatibility | Same |

> [!WARNING]
> Load **one edition at a time**. Both define `TEXTFRAME` and share the `TEXTFRAMER` XData names, so running both in one session makes them race to update the same frames.

---

## ⚡ Quick start

### AutoLISP edition (recommended for daily use)

1. In ZWCAD or AutoCAD, run `TEXTFRAMERUNLOAD` if an older Encase build is loaded.
2. Run `APPLOAD` and select `lisp/TextFramer.lsp`.
3. Confirm the banner: `Encase LISP 2026.12.18.1 loaded.`
4. Run `TEXTFRAME` or its alias `ENCASE`, select your text, choose a shape, and click **Apply Frame**.
5. Optional: add `TextFramer.lsp` to the startup suite and run `TEXTFRAMERELOAD`.

```text
TEXTFRAME          Frame or restyle selected text with the dialog
TEXTFRAMEOBJECT    Frame lines, arcs, circles, blocks, and more
TEXTFRAMEGROUP     Share one frame across several texts
TEXTFRAMEDIAG      Inspect links, orphans, reactors, rules, and updates
TEXTFRAMEHELP      Print the command summary
```

### Validate your install

Load `tests/TextFramer.Selftest.lsp` in a **scratch drawing** and run:

```text
TEXTFRAMERTEST
```

The self-test creates temporary objects, exercises every shape and feature, cleans up after itself, and prints `TEXT FRAMER SELFTEST OK` when all checks pass. Do not run it in a production drawing.

### .NET edition

```text
NETLOAD → dist\ZWCAD\TextFramer.ZWCAD.dll      (ZWCAD 2026)
NETLOAD → dist\AutoCAD\TextFramer.AutoCAD.dll  (AutoCAD 2021–2024)
TEXTFRAME
```

Keep all three DLLs together in the same folder. See **[docs/INSTALLATION.md](docs/INSTALLATION.md)** for unblocking, trusted locations, startup suites, and SDK notes.

---

## 🛠️ Auto-update

Encase ships with a **built-in update channel** that is enabled by default. When an update source is available, Encase checks when the LISP file loads, compares build numbers, validates the downloaded payload, and stages any newer build. Nothing is replaced until you confirm with `TEXTFRAMEUPDATE Apply`.

```text
TEXTFRAMEUPDATE → Check     Read the update source and stage a newer build
TEXTFRAMEUPDATE → Apply     Write the staged build, keeping a .bak backup
TEXTFRAMEUPDATE → Status    Show channel, target, auto-check, and staging state
TEXTFRAMEUPDATE → Feed      Use a custom HTTP(S)/file source, disable, or restore built-in
TEXTFRAMEUPDATE → Target    Set the LISP file path (or clear it)
TEXTFRAMEUPDATE → Auto      Turn check-at-load on or off
```

Every payload is verified before staging: newer semver-style build number, `*tf-build*` declaration present, `TEXTFRAME` command present, and balanced LISP parentheses (ignoring strings and comments). A failed replace restores the previous target from `<target>.bak`.

Read the full guide in **[docs/UPDATES.md](docs/UPDATES.md)**.

---

## 📚 Documentation

| Guide | What's inside |
| --- | --- |
| [Documentation index](docs/README.md) | Map of every guide with quick links. |
| [Installation](docs/INSTALLATION.md) | AutoLISP and .NET setup, self-test, startup suites, first-run checklist. |
| [User guide](docs/USER-GUIDE.md) | Daily workflow, dialog options, backgrounds, fill modes, presets, defaults, settings files. |
| [Command reference](docs/COMMANDS.md) | Every AutoLISP command, aliases, behavior, and examples. |
| [Shapes & native entities](docs/SHAPES.md) | Shape geometry, DXF bulges, ellipse/circle profiles, fills. |
| [Automation & internals](docs/AUTOMATION.md) | Profile layer, XData contract, reactors, group frames, rules, repair, architecture. |
| [Updates](docs/UPDATES.md) | Built-in update channel, custom feeds, staging, validation, backups, troubleshooting. |
| [Development](docs/DEVELOPMENT.md) | Project layout, build scripts, SDK builds, LISP conventions, release checklist. |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Symptom → fix table for loading, frames, fills, groups, updates, and builds. |
| [Changelog](CHANGELOG.md) | Version history and validation notes. |

---

## 🗂️ Project layout

```text
.
├── lisp/
│   ├── TextFramer.lsp        Full AutoLISP plugin (source of truth, embedded DCL)
│   └── TextFramer.dcl        Generated standalone dialog
├── tests/
│   ├── TextFramer.Selftest.lsp   In-CAD AutoLISP self-test
│   └── TextFramer.Core.Tests/    .NET geometry/link/style test harness
├── src/
│   ├── TextFramer.Core/      Geometry, shapes, style, link codec (no CAD references)
│   ├── TextFramer.UI/        WinForms dialog, preview, theme, controls
│   ├── TextFramer.Host/      Shared AutoCAD/ZWCAD adapter
│   ├── TextFramer.ZWCAD/     ZWCAD 2026 project
│   └── TextFramer.AutoCAD/   AutoCAD 2021–2024 project
├── demo/TextFramer.Demo/     Standalone GUI demo
├── scripts/                  Build and validation scripts
├── docs/                     Banner, screenshot, and documentation guides
├── dist/                     Prebuilt .NET editions and GUI demo
├── update.txt                Built-in update manifest
├── CHANGELOG.md
└── README.md
```

---

## 🧭 Good to know

- **Frames are native, not associative.** Auto-fit is powered by Encase reactors, so keep the plugin loaded while editing framed drawings.
- **One frame per standalone object.** Grouped texts share one frame owned by the group primary; secondary members keep membership XData only.
- **Copies keep the source link until edited.** If you copy a frame with its text, run `TEXTFRAMECLEAN` to pair and reassign the copied frame, or frame the copy again.
- **Manual resize is shape-aware.** Stretch the main frame outline to resize it; the double outline, shadow, and fill follow, and curved shapes rebuild from canonical geometry instead of stretched vertices. Manual size survives text edits and auto-fit, while explicit restyle or re-apply resets it. Cloud frames clamp to a valid cloud when an aspect ratio exceeds 9:1.
- **Layouts refresh locally.** Editing refreshes reactors in the active space; use `TEXTFRAMERELOADALL` or `TEXTFRAMEBATCH` for bulk work across layouts.
- **Wipeout masks are polyline-only.** Native ellipse and circle frames use a hatch fill, with pattern and gradient fallbacks where the host requires them.
- **Experimental extents.** Tables, multileaders, and block references rely on host-provided extents; `TEXTFRAMEOBJECT` frames arbitrary objects from their bounding boxes.
- **LISP files are CRLF.** Keep `lisp/TextFramer.lsp`, `lisp/TextFramer.dcl`, and the LISP self-test in CRLF line endings for ZWCAD.

<p align="center">
  <sub>Built for clean drawings and calm workflows. Source: <a href="https://github.com/learnerarchitecture-debug/encase">learnerarchitecture-debug/encase</a></sub>
</p>
