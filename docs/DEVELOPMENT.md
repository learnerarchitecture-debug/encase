# 🛠️ Development

Encase keeps a pure AutoLISP edition and a .NET edition in one repository. The AutoLISP path is the validated daily-driver edition; the .NET path shares the same geometry core and link contract.

---

## 🗂️ Repository layout

```text
.
├── lisp/
│   ├── TextFramer.lsp             Main AutoLISP plugin (source of truth, embedded DCL)
│   └── TextFramer.dcl             Generated standalone dialog
├── tests/
│   ├── TextFramer.Selftest.lsp    In-CAD AutoLISP self-test
│   └── TextFramer.Core.Tests/     Core geometry/link/style test harness
├── src/
│   ├── TextFramer.Core/           Geometry, shapes, style, link codec (no CAD references)
│   ├── TextFramer.UI/             WinForms dialog, preview, theme, controls
│   ├── TextFramer.Host/           Shared AutoCAD/ZWCAD adapter
│   ├── TextFramer.ZWCAD/          ZWCAD 2026 project
│   └── TextFramer.AutoCAD/        AutoCAD 2021–2024 project
├── demo/TextFramer.Demo/          Standalone GUI demo
├── scripts/                       Build and validation scripts
├── docs/                          Banner, screenshot, and guides
├── update.txt                     Built-in update manifest
├── CHANGELOG.md
└── README.md
```

Build intermediates go to `build/` and release outputs go to `dist/`. The release snapshot includes `dist/` so the .NET editions are available without rebuilding.

---

## 🧰 Build scripts

The repository includes SDK-style projects for Visual Studio / MSBuild and PowerShell scripts that use the legacy .NET Framework compiler (`csc.exe`). The scripts are the validated build path on a machine without the .NET SDK.

```powershell
# ZWCAD 2026 plugin -> dist\ZWCAD
powershell -ExecutionPolicy Bypass -File scripts\build-zwcad.ps1

# AutoCAD 2021-2024 plugin -> dist\AutoCAD
powershell -ExecutionPolicy Bypass -File scripts\build-autocad.ps1

# Standalone GUI demo -> dist\Demo
powershell -ExecutionPolicy Bypass -File scripts\build-demo.ps1

# Geometry, link codec, and style tests -> build\tests
powershell -ExecutionPolicy Bypass -File scripts\test-core.ps1

# Validate TextFramer.lsp and regenerate lisp\TextFramer.dcl
powershell -ExecutionPolicy Bypass -File scripts\build-lisp.ps1
```

`build-lisp.ps1` checks parenthesis/string balance and embedded DCL balance, then writes `lisp\TextFramer.dcl`. It prints `LISP CHECK OK`, `DCL CHECK OK`, and source line counts.

Pass custom install locations if the host is not in the default folder:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-zwcad.ps1 -ZWCADPath 'D:\Apps\ZWCAD 2026'
powershell -ExecutionPolicy Bypass -File scripts\build-autocad.ps1 -AutoCADPath 'D:\Apps\AutoCAD 2024'
```

The AutoCAD build needs `AcCoreMgd.dll`, `AcDbMgd.dll`, and `AcMgd.dll` from an AutoCAD installation, the ObjectARX SDK, or the Autodesk NuGet packages `AutoCAD.NET`, `AutoCAD.NET.Core`, and `AutoCAD.NET.Model` (version `24.3.0` for AutoCAD 2024). Extract those three DLLs into one folder and pass it to `-AutoCADPath`.

---

## 🧱 SDK-style projects

Open individual project files in Visual Studio, or build with the .NET SDK:

```powershell
dotnet build src\TextFramer.ZWCAD\TextFramer.ZWCAD.csproj -c Release
dotnet build src\TextFramer.AutoCAD\TextFramer.AutoCAD.csproj -c Release
dotnet build demo\TextFramer.Demo\TextFramer.Demo.csproj -c Release
dotnet build tests\TextFramer.Core.Tests\TextFramer.Core.Tests.csproj -c Release
```

Override host paths when needed:

```powershell
dotnet build src\TextFramer.ZWCAD\TextFramer.ZWCAD.csproj -c Release -p:ZWCADPath="D:\Apps\ZWCAD 2026"
dotnet build src\TextFramer.AutoCAD\TextFramer.AutoCAD.csproj -c Release -p:AutoCADPath="D:\Apps\AutoCAD 2024"
```

All projects target `net48`. Host projects compile shared files from `src\TextFramer.Host` with either the `ZWCAD` or `AUTOCAD` symbol.

### Run the GUI without CAD

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-demo.ps1
dist\Demo\TextFramer.Demo.exe
```

The demo uses the real dialog and preview with sample text, so the interface can be inspected without starting either CAD host.

---

## 📝 AutoLISP conventions

The AutoLISP edition has strict host compatibility constraints:

1. **CRLF line endings** — `lisp/TextFramer.lsp`, `lisp/TextFramer.dcl`, and `tests/TextFramer.Selftest.lsp` must stay CRLF for ZWCAD. `build-lisp.ps1` enforces CRLF on its outputs.
2. **Three-argument `if` only** — ZWCAD treats an `if` form with more than three arguments as a load-time syntax error. Use `progn` or nested `if`/`cond` for multiple branches.
3. **No `let` / `let*`** — keep to portable AutoLISP; declare locals in the `defun` argument list after `/`.
4. **Guard host calls** — wrap ActiveX, `entmake`, file, and COM calls in `vl-catch-all-apply` where failure is possible.
5. **Embedded DCL block** — edit the DCL strings between `;;; DCL-BEGIN` and `;;; DCL-END`, then run `scripts\build-lisp.ps1` to regenerate `lisp\TextFramer.dcl`.
6. **Source of truth** — `lisp\TextFramer.lsp` contains the dialog and all logic; the standalone `.dcl` is generated.
7. **XData stability** — preserve application names and link prefixes (`TEXTFRAMER`, `TEXTFRAMER_FRAME`, `TEXTFRAMER_OPTS`, `TEXTFRAMER_AUX`, `TEXTFRAMER_GROUP`) and the `T1|...` / `F1|...` / `G1|...` formats.
8. **Branding** — the product name is **Encase**; technical filenames and command names stay `TextFramer`/`TEXTFRAME*`.

---

## 🧪 Testing

### In-CAD self-test

```text
APPLOAD → lisp\TextFramer.lsp
APPLOAD → tests\TextFramer.Selftest.lsp
TEXTFRAMERTEST
```

Run only in a scratch drawing. The self-test validates:

- shape profiles, bulges, ellipse/circle geometry, and native entity types for all nine shapes;
- option defaults, validation, round-trips, pattern/gradient options;
- links, owner XData, auxiliary outer/shadow/fill entities;
- auto-fit refresh, manual resizing with canonical shape rebuild and manual override persistence/reset, MTEXT, attributes, erase cleanup, presets, defaults, rules;
- quick preset apply, frame-any-object, group frames, copied-frame repair, diagnostics;
- update helpers, local staging/apply, backup, and cleanup.

### Core .NET tests

```powershell
powershell -ExecutionPolicy Bypass -File scripts\test-core.ps1
```

These compile `TextFramer.Core` with `csc.exe` and verify geometry, shape outlines, link codec, and style behavior without CAD.

---

## 🚀 Release checklist

1. Update build strings together:
   - `*tf-build*` in `lisp\TextFramer.lsp`
   - `*tf-test-build*` in `tests\TextFramer.Selftest.lsp`
   - `Version=` in `update.txt`
2. If the LISP payload location changes, update `URL=` in `update.txt` accordingly.
3. Run `scripts\build-lisp.ps1` to validate LISP/DCL and regenerate `lisp\TextFramer.dcl`.
4. Run the .NET core tests if core sources changed.
5. Verify CRLF and balance/lint checks on the LISP and self-test files.
6. Load the build in ZWCAD/AutoCAD in a scratch drawing and run `TEXTFRAMERTEST`; confirm `TEXT FRAMER SELFTEST OK`.
7. Update documentation status/changelog once validated.
8. Publish source, docs, `lisp/`, `tests/`, and updated `update.txt` to the source repository.
9. Refresh distribution copies.

---

## ✅ Validation status

| Build | Status | Notes |
| --- | --- | --- |
| `2026.12.15.2` | ✅ Validated in ZWCAD 2026 | Passed full in-CAD self-test including native ELLIPSE, unit conversion, reactors, auto-framing, auxiliary entities, fill, presets, defaults, ATTDEF/ATTRIB. |
| `2026.12.16.1` | 🟡 Pending host validation | Native entities for nine shapes and extended automation suite added with self-test coverage. |
| `2026.12.17.1` | 🟡 Pending host validation | Built-in update channel wired to the default source, default check-at-load, docs refresh; self-test updated. |
| `2026.12.18.1` | 🟡 Pending host validation | Dynamic manual frame resizing with canonical shape rebuild, manual size persistence/reset, and frame reactors; self-test updated. |

The .NET hosts compile against official AutoCAD 2024 reference assemblies and ZWCAD 2026, but have not been runtime-tested inside AutoCAD or ZWCAD in this workspace.

---

<p align="center">
  <a href="README.md">← Documentation index</a> · <a href="TROUBLESHOOTING.md">Troubleshooting →</a>
</p>
