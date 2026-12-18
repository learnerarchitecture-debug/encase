# 🚀 Installation

Encase ships in two editions. Pick **one** for a CAD session:

- **AutoLISP edition** — pure LISP + generated DCL, no compiler or DLLs. This is the recommended edition for daily use and the home of all extended features.
- **.NET edition** — three managed DLLs for ZWCAD 2026 or AutoCAD 2021–2024 (x64, .NET Framework 4.8). Keeps the classic feature set.

> [!WARNING]
> Load either the AutoLISP edition or the .NET edition in a session — **never both**. They both define `TEXTFRAME` and share the `TEXTFRAMER` XData names, so they race to update the same frames.

---

## 🟢 AutoLISP edition

### Requirements

| Host | Notes |
| --- | --- |
| ZWCAD / AutoCAD | Any host with AutoLISP and DCL support plus ActiveX (`vl-load-com` is called at load time). |

No compiler and no extra DLLs are required.

### Files

```text
lisp/TextFramer.lsp     Full plugin, including the embedded dialog source
lisp/TextFramer.dcl     Generated standalone dialog (optional)
```

The `.lsp` is the source of truth. It writes its dialog to `%TEMP%\TextFramer\TextFramer.dcl` each time the dialog opens, so you do not have to copy the `.dcl` anywhere. If you edit the embedded DCL block, run `scripts\build-lisp.ps1` to regenerate the standalone `.dcl`.

### Install steps

1. Start ZWCAD or AutoCAD.
2. If an older Encase build is already loaded, run `TEXTFRAMERUNLOAD` first.
3. Run `APPLOAD` and select `lisp/TextFramer.lsp`.
4. Confirm the banner:

   ```text
   Encase LISP 2026.12.18.1 loaded. Run TEXTFRAMEHELP for commands.
   ```

5. Run `TEXTFRAME` or its alias `ENCASE`.
6. Add the same file to the host's startup suite if Encase should load in every session.

> [!TIP]
> The standalone `.dcl` is optional at runtime. Keep it beside the `.lsp` for reference or packaging; the plugin always writes its own temporary copy before calling `load_dialog`.

### First-run check

Load `tests/TextFramer.Selftest.lsp` in a **scratch drawing** and run:

```text
TEXTFRAMERTEST
```

The test creates temporary TEXT, MTEXT, LINE, block, and frame entities, exercises all nine shapes and the extended features, verifies refresh and removal, deletes its own objects, and prints `TEXT FRAMER SELFTEST OK` when every check passes. Do not run it in a production drawing.

If the loaded build does not match the self-test build, `TEXTFRAMERTEST` refuses to run and prints both versions. Run `TEXTFRAMERUNLOAD`, reload `lisp/TextFramer.lsp`, then reload the self-test.

> [!NOTE]
> Some hosts cannot create a hatch fill through ActiveX. In that case the self-test records a `NOTE` for the fill checks and does not fail the run.

### Starting fresh after an update

After `TEXTFRAMEUPDATE Apply` replaces the target LISP file:

1. Run `TEXTFRAMERUNLOAD`.
2. Reload `lisp/TextFramer.lsp` (or restart the host).
3. Run `TEXTFRAMERELOAD` to reconnect existing frames.

See **[UPDATES.md](UPDATES.md)** for details.

---

## 🔵 .NET edition

### Requirements

| Host | Version | Runtime |
| --- | --- | --- |
| ZWCAD (.NET) | 2026 | .NET Framework 4.8 (x64) |
| AutoCAD (.NET) | 2021–2024 | .NET Framework 4.8 (x64) |

AutoCAD 2025 and newer use .NET 8 and are not covered by this build. The AutoLISP edition is not tied to the .NET runtime version.

### Files

Keep these three DLLs together in the same folder:

```text
TextFramer.ZWCAD.dll      (or TextFramer.AutoCAD.dll)
TextFramer.Core.dll
TextFramer.UI.dll
```

### ZWCAD 2026

1. Start ZWCAD.
2. Run `NETLOAD`.
3. Select `dist\ZWCAD\TextFramer.ZWCAD.dll`.
4. Run `TEXTFRAME`.

### AutoCAD 2021–2024

1. Start AutoCAD.
2. Run `NETLOAD`.
3. Select `dist\AutoCAD\TextFramer.AutoCAD.dll`.
4. Run `TEXTFRAME`.

If AutoCAD blocks the assembly, add the plugin folder to **Options → Files → Trusted Locations**, or set `SECURELOAD` to `0` for the session. Unblock DLLs first if they were downloaded: right-click each file → **Properties** → **Unblock**.

To load the plugin in every session, add it to the host's startup suite (`APPLOAD` → **Startup Suite** in AutoCAD; the equivalent startup application list in ZWCAD).

> [!NOTE]
> The .NET edition keeps the classic feature set: eight shapes, closed `LWPOLYLINE` frames for every shape, and the four core commands. Native ellipse/circle/bulged frames and the extended automation features are AutoLISP-only.

---

## ✅ First-run checklist

- [ ] Only one edition is loaded.
- [ ] The load banner shows build `2026.12.18.1` (AutoLISP).
- [ ] `TEXTFRAME` opens the dialog and frames a test text in a scratch drawing.
- [ ] `TEXTFRAMERTEST` reports `TEXT FRAMER SELFTEST OK`.
- [ ] Optional: `TEXTFRAMEUPDATE Status` shows the built-in update channel, the target file, and check-at-load status.
- [ ] Optional: `TEXTFRAMEDIAG` reports zero missing frames and zero orphan frames on a clean drawing.

---

<p align="center">
  <a href="README.md">← Documentation index</a> · <a href="USER-GUIDE.md">User guide →</a>
</p>
