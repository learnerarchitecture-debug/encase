# 🕘 Changelog

All notable changes to Encase are recorded here. Build numbers use a `YYYY.MM.DD.N` date-based scheme.

---

## 🟡 2026.12.18.1 — pending host validation

**Theme:** dynamic manual frame resizing that preserves shape identity

### Manual frame resizing
- Primary frames now carry an object reactor that detects manual grip or `STRETCH` edits and rebuilds the frame around the new bounds.
- Manual expansion per side (left, right, top, bottom) is stored in `TEXTFRAMER_AUX` under `MANUAL` relative to the auto-fitted base, so later text edits and auto-fit refreshes grow or shrink the base while keeping the manual size.
- Resized frames are rebuilt from canonical geometry instead of scaling vertices:
  - Pill keeps true stadium ends; Rounded keeps quarter-circle corner bulges.
  - Chamfer, Tag, and Callout recalculate their details for the new bounds.
  - Ellipse and Circle stay native `ELLIPSE` and `CIRCLE` entities; Circle remains a true circle.
  - Cloud picks scallop counts (2-9 per edge) and solves its base rectangle so the real bulged outline hits the requested bounds; aspect ratios beyond 9:1 fall back to a valid cloud at the minimum reachable span.
- Double outlines preserve their gap and apply the same manual expansion; shadows and fills follow the resized primary profile.
- Manual size survives text edits, auto-fit/annotation refreshes, reload, and copied-frame repairs.
- Explicit style application resets manual size: `TEXTFRAME`, `TEXTFRAMERESTYLE`, `TEXTFRAMEMATCH`, `TEXTFRAMEPRESETAPPLY`, `TEXTFRAMEOBJECT`, and frame manager edits.
- Frame reactors are detached when frames are erased or replaced; `TEXTFRAMERUNLOAD` removes marked object, editor, and sysvar reactors and clears pending frame state.

### Self-test and validation
- Added `tf-test-manual-resize` coverage: resized bounds for all nine shapes, Pill/Rounded bulges, native Ellipse/Circle geometry, exact Cloud bounds across aspect ratios, manual encode/decode and zero clearing, primary frame reactor attachment, manual size across text refresh, reset on restyle, and simulated stretched Pill capture.
- Static checks: LISP lint, malformed-`if` scan, and the LISP/.NET geometry equivalence harness pass.
- **Not yet validated in CAD:** run `TEXTFRAMERTEST` in a scratch drawing and test grip stretching on each shape.

---

## 🟡 2026.12.17.1 — pending host validation

**Theme:** built-in update channel + documentation refresh

### Updates
- Wired the built-in update channel to the default source manifest (`update.txt`).
- Enabled automatic update checking at load by default (`AutoUpdate=1` when no explicit setting exists); manual **Check** and **Apply** remain available.
- Added update-source resolution helpers:
  - blank/missing `UpdateFeed` falls back to the built-in channel;
  - `NONE` disables checks and is stored persistently;
  - `DEFAULT` restores the built-in channel;
  - custom HTTP(S) URLs and local file paths remain supported.
- Status and diagnostics now show the built-in channel by name instead of an internal address.
- Added self-test coverage for built-in channel resolution, disabled sentinel, custom sources, and blank fallback.

### Documentation
- Rewrote `README.md` with a colorful banner, badges, feature highlights, shape gallery, quick start, update overview, and a full documentation map.
- Added `docs/banner.svg` hero banner.
- Added a complete documentation suite:
  - `docs/README.md` — documentation index and reading paths
  - `docs/INSTALLATION.md` — AutoLISP and .NET setup, self-test, checklists
  - `docs/USER-GUIDE.md` — daily workflow, dialog options, backgrounds, rules, groups, settings
  - `docs/COMMANDS.md` — full command and keyword reference with examples
  - `docs/SHAPES.md` — nine shapes, entity mapping, profile model, bulges, fills
  - `docs/AUTOMATION.md` — XData contract, reactors, group protocol, repair, update pipeline
  - `docs/UPDATES.md` — built-in channel, custom sources, validation, apply/backup, troubleshooting
  - `docs/DEVELOPMENT.md` — layout, build scripts, LISP conventions, release checklist
  - `docs/TROUBLESHOOTING.md` — symptom/fix reference
- Added root `update.txt` manifest for the built-in update channel.

### Validation
- Static checks: LISP/DCL balance, LWF form/arity lint, malformed-`if` scan, geometry/link equivalence harness, CRLF checks, self-test syntax and balance.
- **Not yet validated in CAD:** run `TEXTFRAMERTEST` in a scratch drawing and confirm `TEXT FRAMER SELFTEST OK`.

---

## 🟡 2026.12.16.1 — pending host validation

**Theme:** native entities for every shape + extended automation

### Shapes and native entities
- Added native entity creation and live update for all nine shapes:
  - `LWPOLYLINE` straight for Rectangle, Chamfer, Tag, Callout;
  - bulged `LWPOLYLINE` (DXF group 42) for Rounded, Pill, Cloud;
  - native `ELLIPSE` for Ellipse;
  - native `CIRCLE` for Circle.
- Added the ninth **Callout** shape (shape index 8) with a directional tail.
- Added a profile layer carrying dense boundary points plus native geometry (bulged vertices, ellipse center/axis/ratio, circle center/radius), with bulge tessellation and unified translate/validity helpers.
- Updated fill creation: wipeout for polyline profiles; hatch for ellipse/circle and pattern/gradient modes.

### Extended automation
- Pattern hatch (BG 3) and gradient fill (BG 4) with options `BGPAT`, `BGSCALE`, `BGANGLE`, `GRADNAME`; ActiveX hatch engine with `entmake` fallback.
- Smart auto-frame rules by layer/text-style wildcard (`TEXTFRAMEAUTORULE` / `TEXTFRAMERULES`), persisted as `AutoRule=` lines.
- Group frames (`TEXTFRAMEGROUP` / `TEXTFRAMEUNGROUP`) with primary-owned shared frame, membership XData, deferred group refresh, and member removal behavior.
- Frame any object (`TEXTFRAMEOBJECT`) with bounding-box target reading, flat-geometry fallback, and linked-object refresh behavior.
- Copied-frame repair and group cleanup in `TEXTFRAMECLEAN`.
- Quick preset apply (`TEXTFRAMEPRESETAPPLY` and `TEXTFRAMEPRESET` → Apply).
- Diagnostics command (`TEXTFRAMEDIAG`) and enriched `TEXTFRAMESTATUS`.
- Built-in update helpers/commands (`TEXTFRAMEUPDATE`), manifest/LISP version parsing, LISP balance validation, staging, `.new` write, `.bak` backup, and replace/restore apply flow.
- Reload/discovery updated for arbitrary framed objects and group primaries.

### Self-test and docs
- Updated `tests/TextFramer.Selftest.lsp` for nine shapes/native entity checks and new tests for profiles, rules, updates, preset apply, object framing, groups, copied-frame repair, diagnostics, and update apply.
- Added fill option checks and gradient option round-trips.
- Self-test restores the user's settings file after preset-apply test.

### Validation
- Static lint/eval/balance checks passed.
- **Not yet validated in CAD:** this build was superseded by `2026.12.17.1` before in-CAD confirmation.

---

## ✅ 2026.12.15.2 — validated in ZWCAD 2026

**Theme:** native ellipse frames, unit-aware spacing, documentation baseline

- Added native `ELLIPSE` frames for the Ellipse shape with in-place updates.
- Added drawing-unit detection (`INSUNITS`, `MEASUREMENT` fallback) and unit-aware absolute spacing conversion.
- Fixed ZWCAD reactor list handling, visibility checks, auto-frame target handling, and DRAWORDER prompt noise.
- Expanded self-test coverage for native ellipse, unit conversion, reactors, auto-framing, auxiliary entities, fill, presets, drawing defaults, and ATTDEF/ATTRIB handling.
- Passed the full in-CAD self-test in ZWCAD 2026.
- Established the validated AutoLISP daily-driver baseline and documentation set.

---

## Earlier builds

- Added the AutoLISP edition with embedded DCL dialog, extended options (per-side/absolute padding, double outline, shadow, linetype, true color, transparency, locked layer, backgrounds), presets, drawing defaults, frame manager, annotation refresh, extended object types, and workflow commands.
- Added ZWCAD 2026 and AutoCAD 2021–2024 .NET hosts, shared core geometry/style/link codec, standalone GUI demo, and PowerShell build scripts.
- Initial Text Framer release with dialog, preview, eight classic shapes, auto-fit reactors, XData links, and reload/unload commands.

---

<p align="center">
  <a href="docs/README.md">Documentation index</a> · <a href="README.md">README</a>
</p>
