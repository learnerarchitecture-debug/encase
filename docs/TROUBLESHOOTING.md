# 🩺 Troubleshooting

Use this guide when something does not behave as expected. Start with `TEXTFRAMEDIAG` and `TEXTFRAMESTATUS` in the AutoLISP edition — they show the active style, unit context, link counts, reactors, rules, presets, and update state in one place.

---

## 🔌 Loading and commands

| Symptom | Fix |
| --- | --- |
| `TEXTFRAME` is unknown in the .NET edition | The plugin did not load. Run `NETLOAD` again and check the command line for errors. |
| `NETLOAD` reports a bad image or missing assembly | Keep `TextFramer.Core.dll` and `TextFramer.UI.dll` beside the host DLL. Confirm you are using the 64-bit host and .NET Framework 4.8 is installed. |
| AutoCAD refuses to load a DLL | Unblock the files (Properties → Unblock) and add the folder to **Trusted Locations**, or set `SECURELOAD` to `0` for the session. |
| AutoLISP: `TEXTFRAME` unknown after `APPLOAD` | Check the command line for a load error. Encase requires AutoLISP with ActiveX support (`vl-load-com` is called at load time). |
| AutoLISP: old build still active after reload | Run `TEXTFRAMERUNLOAD`, reload `lisp/TextFramer.lsp`, and confirm the banner shows the expected build. |
| AutoLISP: self-test refuses to run | The loaded build does not match `*tf-test-build*`. Unload, reload `lisp/TextFramer.lsp`, then reload `tests/TextFramer.Selftest.lsp`. |
| AutoLISP: dialog does not open | Make sure `%TEMP%` is writable; Encase writes `%TEMP%\TextFramer\TextFramer.dcl` before `load_dialog`. |
| Both editions behave strangely | Both are loaded. Unload one and reopen the drawing; they share command and XData names. |

---

## 🖼️ Frames and fitting

| Symptom | Fix |
| --- | --- |
| Frames stop auto-fitting | Encase was unloaded or the host restarted. Reload it; links reconnect on load. In AutoLISP run `TEXTFRAMERELOAD` in the current space. |
| Nothing is framed | The text may be empty, zero-size, inside a block definition, or not in model/paper space. Encase frames objects directly in a layout. |
| Frame shape looks odd or returns to the auto-fit after stretching | Resize the main outline with grips or `STRETCH`; Encase rebuilds the canonical shape and stores the expansion per side. Explicit restyle or re-apply resets manual size by design. For Cloud frames, aspect ratios beyond 9:1 clamp to the minimum span allowed by 2-9 scallops per edge. |
| Grip stretching does not rebuild a frame | Ensure the build's frame reactor is attached (`TEXTFRAMEDIAG` shows reactor counts); run `TEXTFRAMERELOAD` to reconnect, and confirm Encase is loaded. |
| Frame hides the text | Frames are moved to the bottom of draw order on creation. If draw order changed later, run `DRAWORDER` or re-apply. If the frame layer is locked, Encase unlocks it temporarily for its own updates; unlock manually to reorder yourself. |
| Frame is above other geometry after loading an old drawing | Old drawings may predate draw-order handling. Run `TEXTFRAMERELOAD` or re-apply frames. |
| AutoLISP: frames cannot be created/removed on the frame layer | Unlock the layer manually, or enable **Lock frame layer** so Encase manages `TEXT-FRAME-LOCK` and temporarily unlocks it for updates. |
| Grouped texts frame individually or group frame is stale | Ungroup with `TEXTFRAMEUNGROUP` and regroup with `TEXTFRAMEGROUP`; run `TEXTFRAMECLEAN` to clear stale membership and rebuild a broken group frame. |
| Grouped member does not refresh | Ensure the member still has `G1|<primary>` membership XData and the primary is alive. `TEXTFRAMECLEAN` repairs stale membership; `TEXTFRAMERELOAD` reconnects reactors. |
| Rotated object frame is larger than expected | Blocks and nested content use host-provided extents, which can overestimate rotated geometry. This is an experimental path. |
| Attribute frame does not move with its block | Framing an `ATTRIB` links the attribute, not the parent `INSERT`. Run `TEXTFRAMERELOAD` or re-apply after moving the block. |
| Linked object in another layout is stale | Reactors refresh the active space. Activate that layout and run `TEXTFRAMERELOAD`, or use `TEXTFRAMERELOADALL`. |

---

## 🎨 Shapes and fills

| Symptom | Fix |
| --- | --- |
| AutoLISP: no background fill appears | The host may refuse `AddHatch` or the wipeout fallback. Run `TEXTFRAMERTEST`; fill checks are skipped with a `NOTE` when neither entity can be created. Try another background mode. |
| Pattern hatch looks like simple 45° lines | The ActiveX hatch path was unavailable, so the generic `entmake` line-pattern fallback was used. |
| Gradient shows as solid fill | The host could not create a gradient hatch; Encase fell back to solid. |
| Wipeout mode ignored on Ellipse or Circle frame | Wipeout masks are polyline-only. Native ellipse and circle frames use a hatch fill. |
| Fill disappeared after editing/exploding the frame | Fill entities are boundary-linked to the frame. Re-apply the frame or run `TEXTFRAMECLEAN`. |
| Callout shape missing | Callout (shape index 8) is AutoLISP-only. Update to the latest AutoLISP build; the .NET edition keeps the classic eight shapes. |

---

## 📋 Links, copies, and cleanup

| Symptom | Fix |
| --- | --- |
| Copied frame not updated | Run `TEXTFRAMECLEAN` to pair the copied orphan frame with the copied object, or re-apply the frame on the copy. Use `TEXTFRAMEDIAG` to inspect linked, missing, and orphan counts. |
| Duplicate or orphan frames after manual edits | Run `TEXTFRAMECLEAN`; it removes orphan frames, repairs broken links, and cleans group membership. |
| `TEXTFRAMEDIAG` reports missing frames | Frames were deleted or the link is stale. `TEXTFRAMERELOAD` rebuilds missing frames in the current space; `TEXTFRAMERELOADALL` covers every layout. |
| Extended object framing fails | Enable `TEXTFRAMEEXTENDED`. Tables, multileaders, and blocks rely on host extents and are experimental. Use `TEXTFRAMEOBJECT` for arbitrary objects directly. |
| Preset apply did not keep my session style | `TEXTFRAMEPRESETAPPLY` applies the preset and also makes it the session style. Use `TEXTFRAMERESTYLE` to apply to framed objects without changing the current style. |

---

## 🔄 Updates

| Symptom | Fix |
| --- | --- |
| Update check says checks are disabled | Feed is set to `NONE`. Run `TEXTFRAMEUPDATE` → **Feed** → `DEFAULT` to restore the built-in channel, or enter a custom source. |
| Update check or apply fails | Configure the source and target with `TEXTFRAMEUPDATE` → **Feed**/**Target**. The source URL/file must be readable, the target folder writable, and the payload must contain `*tf-build*`, `(defun c:TEXTFRAME`, and balanced LISP parentheses. A failed replace restores the old target from `.bak`. |
| Target file not found on Apply | Run `TEXTFRAMEUPDATE` → **Target** and point at the loaded `TextFramer.lsp` (folder paths are completed automatically). |
| Update staged but not applied | Staging is deliberate; run `TEXTFRAMEUPDATE` → **Apply**. |
| New build not active after Apply | Run `TEXTFRAMERUNLOAD`, reload `TextFramer.lsp`, then run `TEXTFRAMERELOAD`. Confirm the new build in the banner. |
| Check at load adds delay offline | Turn off automatic checks: `TEXTFRAMEUPDATE` → **Auto** → `Off`. Manual **Check** still works. |

See **[UPDATES.md](UPDATES.md)** for the complete update workflow.

---

## 🛠️ Building and development

| Symptom | Fix |
| --- | --- |
| AutoCAD build fails | Point `-AutoCADPath` at a folder containing `AcCoreMgd.dll`, `AcDbMgd.dll`, and `AcMgd.dll`. |
| ZWCAD rejects the LISP file at load | Check for malformed `if` forms (more than 3 arguments) and non-CRLF line endings. Run `scripts\build-lisp.ps1` and compare with the self-test build. |
| Self-test fails on fill checks | Some hosts cannot create hatch fills automatically. Fill checks report a `NOTE` and are skipped when unsupported; other failures print `FAIL` with the check name. |
| Core tests fail | Run `scripts\test-core.ps1` and read the compiled test output; geometry/link changes must keep the LISP and .NET cores equivalent. |

---

## 🧭 Diagnostic recipe

When in doubt, run this sequence in a **scratch copy** of the drawing first:

```text
TEXTFRAMEUPDATE Status
TEXTFRAMEDIAG
TEXTFRAMERELOADALL
TEXTFRAMECLEAN
TEXTFRAMEDIAG
TEXTFRAMERTEST
```

`TEXTFRAMEDIAG` should show zero missing and zero orphan frames on a healthy drawing. `TEXTFRAMERTEST` should finish with `TEXT FRAMER SELFTEST OK`.

---

<p align="center">
  <a href="README.md">← Documentation index</a> · <a href="../CHANGELOG.md">Changelog →</a>
</p>
