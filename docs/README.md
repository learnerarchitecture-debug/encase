# 📚 Encase Documentation

<p>
  <img src="https://img.shields.io/badge/build-2026.12.18.1-22c55e?style=flat-square" alt="Build 2026.12.18.1">
  <img src="https://img.shields.io/badge/AutoLISP-ready-38bdf8?style=flat-square" alt="AutoLISP ready">
  <img src="https://img.shields.io/badge/ZWCAD-2026-0ea5e9?style=flat-square" alt="ZWCAD 2026">
  <img src="https://img.shields.io/badge/AutoCAD-2021--2024-f97316?style=flat-square" alt="AutoCAD 2021–2024">
</p>

Welcome to the Encase documentation. Start with the guide that matches what you need right now.

| | Guide | Best for |
| :-: | --- | --- |
| 🚀 | **[Installation](INSTALLATION.md)** | Loading the AutoLISP or .NET edition, startup suites, first-run self-test. |
| 🧑‍🎨 | **[User guide](USER-GUIDE.md)** | Day-to-day framing, dialog options, backgrounds, presets, groups, and settings. |
| ⌨️ | **[Command reference](COMMANDS.md)** | Every command, alias, selection rule, and worked example. |
| 🎭 | **[Shapes & native entities](SHAPES.md)** | The nine shapes, their DXF geometry, bulges, ellipse/circle profiles, and fills. |
| ⚙️ | **[Automation & internals](AUTOMATION.md)** | XData contract, reactors, smart rules, group protocol, repair logic, architecture. |
| 🔄 | **[Updates](UPDATES.md)** | Built-in update channel, custom sources, staging, validation, backup, and recovery. |
| 🛠️ | **[Development](DEVELOPMENT.md)** | Repository layout, build scripts, SDK builds, LISP conventions, release checklist. |
| 🩺 | **[Troubleshooting](TROUBLESHOOTING.md)** | Quick fixes for loading, frames, fills, groups, updates, and host builds. |
| 🕘 | **[Changelog](../CHANGELOG.md)** | Version history and validation status. |

---

## 🧭 Reading paths

### I just want frames on my drawing
1. [Installation → AutoLISP edition](INSTALLATION.md#-autolisp-edition)
2. [User guide → Add or restyle frames](USER-GUIDE.md#-add-or-restyle-frames)
3. [User guide → Dialog options](USER-GUIDE.md#-dialog-options)
4. Run `TEXTFRAMERTEST` in a scratch drawing.

### I want automation without opening the dialog
- [Command reference](COMMANDS.md)
- [User guide → Smart auto-frame rules](USER-GUIDE.md#-smart-auto-frame-rules)
- [User guide → Group frames](USER-GUIDE.md#-group-frames)
- [User guide → Frame any object](USER-GUIDE.md#-frame-any-object)

### I maintain or extend Encase
- [Automation & internals](AUTOMATION.md)
- [Development](DEVELOPMENT.md)
- [Updates](UPDATES.md)
- [Troubleshooting](TROUBLESHOOTING.md)

---

## 🧩 Edition quick map

| Capability | AutoLISP | .NET |
| --- | :-: | :-: |
| `TEXTFRAME`, `TEXTFRAMEREMOVE`, `TEXTFRAMERELOAD`, `TEXTFRAMERUNLOAD` | ✅ | ✅ |
| Auto-fit reactors and shared XData link format | ✅ | ✅ |
| Classic eight shapes | ✅ | ✅ |
| Native `ELLIPSE`, native `CIRCLE`, bulged `LWPOLYLINE`, ninth **Callout** shape | ✅ | — |
| Manual frame resizing that keeps canonical shapes | ✅ | — |
| Per-side/absolute padding, double outline, shadow, linetype, true color, transparency, lock layer | ✅ | — |
| Solid fill, wipeout mask, pattern hatch, gradient fill | ✅ | — |
| Smart auto-frame rules, group frames, frame-any-object, copied-frame repair | ✅ | — |
| Presets, quick preset apply, drawing defaults, frame manager, batch tools | ✅ | — |
| Diagnostics and built-in update channel | ✅ | — |

> [!WARNING]
> Never load both editions in the same CAD session. They define the same `TEXTFRAME` command and share the `TEXTFRAMER` XData application names.

---

<p align="center">
  <a href="../README.md">← Back to README</a>
</p>
