# ⚙️ Automation & Internals

This guide explains how the AutoLISP edition works under the hood: data stored in drawings, reactors, group frames, smart rules, repairs, and the extended feature pipeline.

---

## 🏗️ High-level architecture

```mermaid
flowchart LR
    A[Text / MTEXT / framed object] -->|reactor event| B[Deferred refresh queue]
    B --> C[Command-ended editor reactor]
    C --> D[Read style + options + aux XData]
    D --> E[Layout profile]
    E --> F{Profile kind}
    F -->|POLYLINE| G[LWPOLYLINE with bulges]
    F -->|ELLIPSE| H[ELLIPSE]
    F -->|CIRCLE| I[CIRCLE]
    G --> J[Outer / shadow / fill auxiliaries]
    H --> J
    I --> J
    J --> K[Link + owner XData updated]
    K --> L[Draw order sent behind content]
```

The AutoLISP edition keeps all geometry in LISP, uses ActiveX/`entmake`/`entmod` for entity access, and stores its state in drawing XData and plain text settings files.

---

## 🗂️ XData contract

Encase preserves other applications' XData and uses these application names:

| Application name | Stored on | Purpose |
| --- | --- | --- |
| `TEXTFRAMER` | Framed owner (text or arbitrary object) | Link: `T1\|<frame-handle>\|shape\|padding\|amount\|matchrot\|color\|lw\|uselayer\|layer` |
| `TEXTFRAMER_FRAME` | Frame entity | Owner handle: `F1\|<owner-handle>`; auxiliaries use `F2\|`, `F3\|`, `F4\|` variants |
| `TEXTFRAMER_OPTS` | Framed owner | Extended options: pad mode and per-side values, double, shadow, linetype/scale, true color, transparency, background mode/color/pattern/scale/angle/gradient, lock layer, unit |
| `TEXTFRAMER_AUX` | Framed owner | Auxiliary entity handles (`OUTER`, `SHADOW`, `FILL`), fill state (`FILLMODE`, `FILLCOLOR`, `FILLFRAME`, `FILLGEOM`), `GROUP` member handles, and `MANUAL` side deltas |
| `TEXTFRAMER_GROUP` | Group secondary members | Group membership: `G1\|<primary-handle>` |

### Style list

```lisp
(shape padding amount matchrot color lw uselayer layer options)
```

`options` is an association list with defaults:

| Option | Default | Notes |
| --- | --- | --- |
| `PADMODE` | `0` | `0` proportional, `1` absolute drawing units, per-side values optional. |
| `PADL`, `PADR`, `PADT`, `PADB` | `nil` | Per-side overrides. |
| `DOUBLE` | `0.0` | Outer outline gap; `0` disables. |
| `SHADOWX`, `SHADOWY` | `0.0` | Shadow offset in drawing units. |
| `LT`, `LTS` | `"ByLayer"`, `1.0` | Linetype name and scale. |
| `TC` | `-1` | `-1` off; otherwise 24-bit color. |
| `TRANS` | `-1` | `-1` off; `0..90` transparency percent. |
| `BG` | `0` | `0` none, `1` solid, `2` wipeout, `3` pattern, `4` gradient. |
| `BGC` | `7` | Fill color. |
| `BGPAT` | `"ANSI31"` | Pattern name. |
| `BGSCALE` | `1.0` | Pattern scale. |
| `BGANGLE` | `0.0` | Pattern/gradient angle. |
| `GRADNAME` | `"LINEAR"` | Gradient preset name. |
| `LOCK` | `0` | `1` forces frames onto `TEXT-FRAME-LOCK`. |
| `UNIT` | `0` | Stored absolute-spacing unit for conversion. |

### XData write safety

Writes go through `entmod` and are read back. If a write cannot be verified, or the entity is complex (for example `ACAD_TABLE` or `MULTILEADER`), the write is retried through ActiveX `SetXData`. Erases are guarded with `vlax-erased-p` because `entdel` on an already-erased frame would resurrect it.

---

## ⚡ Reactors and deferred updates

Encase attaches:

- One `vlr-object-reactor` per linked object for modified, erased, and unerased events.
- One `vlr-object-reactor` per primary frame (`F1|<owner>`) for modified events, identified by marker data `(TEXTFRAMER_LISP "FRAME" <owner-handle>)`.
- An editor reactor that applies deferred refreshes when a command ends.
- A sysvar reactor for annotation-scale changes when annotation refresh is enabled.

Refresh requests are queued instead of mutating entities inside reactor callbacks. This avoids reentrancy — updating a frame writes XData, which could otherwise trigger another modification event. The `*tf-busy*` guard provides a second layer of protection.

### Refresh routing

- A **secondary group member** has group XData but no own link. Its refresh routes to the group primary.
- A **group primary** refreshes the shared frame using the union world bounding box of all live members.
- An **arbitrary framed object** is discovered from frame owner data (`F1|<handle>`), refreshed like a linked target, and included by `TEXTFRAMERELOAD`.
- A **copied owner** whose link still points to the source frame gets repaired by `TEXTFRAMECLEAN` before refresh continues.

### Manual frame resize pipeline

1. A frame reactor receives `:vlr-modified` for an `F1|<owner>` primary frame. While `*tf-busy*` is set it ignores the event.
2. If a command is active (`*tf-command-active*`), the owner handle is queued in `*tf-pending-frame*`; otherwise the resize applies immediately under the busy guard.
3. `tf-apply-manual-frame` reads the frame's local bounds in frame axes from the DXF geometry (`LWPOLYLINE` vertices and bulges, `ELLIPSE` center/major/ratio, `CIRCLE` center/radius), derives the four side deltas from the auto-fit base bounds, tidies them, and stores them in `TEXTFRAMER_AUX` under `MANUAL` as comma-separated numbers.
4. `tf-refresh-text` rebuilds the primary profile with `tf-layout-profile-manual`. Each shape's canonical builder runs at the expanded outer bounds, using averaged axes for Circle and solved scallop counts for Cloud, then aligns the result to the requested bounds.
5. The outer double profile receives the same manual deltas (preserving the gap), the shadow translates the resized profile, and the fill signature includes the resized geometry so the fill rebuilds when needed.
6. Text edits and auto-fit refreshes preserve `MANUAL`; explicit style commands call `tf-manual-clear` first so the frame returns to the auto-fitted base.
7. `tf-on-command-ended` clears the command-active flag and flushes queued work in order: erased, groups, pending text, pending frame, auto-frame, annotation.

### `TEXTFRAMERELOAD` / `TEXTFRAMERUNLOAD`

`TEXTFRAMERELOAD` reconnects object reactors for linked entities and group members, then walks frame owners to attach and refresh arbitrary framed objects and group primaries. `TEXTFRAMERUNLOAD` removes Encase's marked reactors without deleting frames or links.

---

## 👯 Group frame protocol

```mermaid
sequenceDiagram
    participant U as User
    participant G as TEXTFRAMEGROUP
    participant P as Primary text
    participant S as Secondary text
    participant F as Shared frame

    U->>G: Select 2+ texts
    G->>P: T1|frame|... link + GROUP handle list
    G->>S: G1|primary-handle in TEXTFRAMER_GROUP
    G->>F: Frame around union bounding box
    S-->>G: Modified event
    G->>P: Redirect refresh to primary
    P->>F: Rebuild from all live members
```

Details:

- The primary keeps the ordered member handle list in its `TEXTFRAMER_AUX` `"GROUP"` key.
- Secondary members keep `G1|<primary-handle>` in `TEXTFRAMER_GROUP`.
- Group refresh requests are queued in `*tf-pending-group*` and flushed at command end.
- `tf-group-prune` drops erased members and their stale XData.
- Removing a secondary via `TEXTFRAMEREMOVE` clears its membership and refreshes the shared frame around the rest.
- Removing the primary or ungrouping via `TEXTFRAMEUNGROUP` restores individual frames for surviving members.
- `tf-clean-groups` validates membership during `TEXTFRAMECLEAN`.

---

## 🧠 Smart auto-frame rules

Rules are stored as `AutoRule=layer-pattern|style-pattern|preset` lines in `%APPDATA%\TextFramer\lisp-settings.ini`.

- Fields are sanitized for `|`, CR, and LF before encoding.
- Blank layer or style patterns become `*`; blank preset means "use the current style".
- Evaluation is first-match-wins in saved order.
- Matching uses case-insensitive `wcmatch` wildcards; comma lists and `~` negation are supported.
- When a new text is detected after an auto-frame command, `tf-apply-auto-targets` selects the preset style for each entity and applies it, then attaches its reactor.
- Explicit preset application (`TEXTFRAMEPRESETAPPLY` / `TEXTFRAMEPRESET` → Apply) calls `tf-apply-preset` and can bypass interactive selection with explicit targets.

---

## 🧰 Frame-any-object pipeline

1. `TEXTFRAMEOBJECT` runs a selection set and filters with `tf-frameable-object-p`.
2. Objects carrying `TEXTFRAMER_FRAME` XData (frames themselves) are rejected; already-linked objects are allowed so they can be refreshed.
3. `tf-read-target` reads the entity's bounding box via `vla-getboundingbox`.
   - Non-text objects accept zero-width or zero-height geometry (flat lines), rejecting only when both dimensions are flat.
   - Structured types (`TEXT`, `MTEXT`, `ATTRIB`, `ATTDEF`, `ACAD_TABLE`, `MULTILEADER`, `INSERT`) still require a real 2D box.
   - Non-text targets use the entity type as content and report a text height of `0` (or group 40 when available).
4. `tf-layout-profile` supplies fallback text height `max(local-height, max(local-width * 0.25, 0.1))` and thin visible bodies for flat geometry.
5. `tf-apply-frame` uses the same fallback for style gaps, creates the frame and auxiliaries, and writes owner/link XData.
6. Frame-owner discovery (`tf-framed-targets-in-space`, `tf-linked-entities-in-space`) includes arbitrary owners by scanning frame owner handles.

---

## 🪄 Copied-frame repair

`tf-repair-copied-frames` runs inside `TEXTFRAMECLEAN`:

1. Collect orphan frames: frame entities with `F1|<handle>` owner data where the owner exists but its link points at a different frame (or has none).
2. Scan live linked candidates in the space via `tf-linked-entities-in-space`, covering text and arbitrary framed objects.
3. Pair each orphan with the best matching candidate by bounding-box containment/proximity.
4. Rewrite the candidate's link handle, rewrite the frame owner data, rebuild the frame in place, and attach the reactor to the candidate.
5. Sources are tracked as used so one orphan is not assigned twice, and original frames are never moved.

The same `TEXTFRAMECLEAN` pass removes orphan frames with missing owners, rebuilds broken links, and validates group membership across all layouts.

---

## 🎨 Background fills

- **BG 1 (solid)** — hatch with fill color.
- **BG 2 (wipeout)** — `WIPEOUT` command when the profile kind is `"POLYLINE"` and `entmake` is allowed; otherwise hatch.
- **BG 3 (pattern)** — ActiveX `vla-AddHatch` with pattern name, scale, and angle; `entmake` fallback emits a generic 45° line pattern transformed by scale and angle.
- **BG 4 (gradient)** — ActiveX gradient hatch with gradient name, angle, and derived contrasting second color; falls back to solid hatch.

Fill geometry comes from the profile's dense `points` boundary. The fill update signature includes background mode, color, pattern name, scale, angle, and gradient name, so option changes trigger a rebuild even if the outline is unchanged.

---

## 🔄 Update pipeline

```mermaid
flowchart TD
    A[TEXTFRAMEUPDATE Check or load-time Auto] --> B[Resolve effective update source]
    B --> C[Fetch manifest or LISP]
    C --> D{Manifest URL/PAYLOAD?}
    D -->|yes| E[Fetch payload]
    D -->|no| F[Use fetched content]
    E --> G[Parse build number]
    F --> G
    G --> H{Newer valid build?}
    H -->|no| I[Report up to date]
    H -->|yes| J{Contains *tf-build* + TEXTFRAME + balanced parens?}
    J -->|no| K[Reject with message]
    J -->|yes| L[Stage in *tf-update-staged*]
    L --> M[TEXTFRAMEUPDATE Apply]
    M --> N[Write target.new, back up target.bak, replace]
```

Updates are staged only; nothing is replaced until `Apply`. See **[UPDATES.md](UPDATES.md)** for the user workflow.

---

## 🧪 Validation harness

- `tests/TextFramer.Selftest.lsp` runs in CAD via `TEXTFRAMERTEST` and covers shapes, native entity types, profiles, manual resizing and frame reactors, options, links, fills, rules, groups, frame-any-object, repair, diagnostics, presets, defaults, and update staging/apply helpers.
- The self-test uses `vl-catch-all-apply` per test, cleans its entities, resets pending queues and guards, and restores its touched settings file.
- The .NET Core harness (`scripts/test-core.ps1`) validates geometry, link codec, and style behavior against the same expected cases; `tf-eval.py` in development mirrors these checks for the LISP implementation.

---

<p align="center">
  <a href="README.md">← Documentation index</a> · <a href="UPDATES.md">Updates →</a>
</p>
