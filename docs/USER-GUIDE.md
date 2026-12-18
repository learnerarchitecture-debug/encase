# 🧑‍🎨 User Guide

This guide covers everyday use of the **AutoLISP edition** in ZWCAD or AutoCAD. For the full command list, see **[COMMANDS.md](COMMANDS.md)**. For geometry details, see **[SHAPES.md](SHAPES.md)**.

---

## ✏️ Add or restyle frames

1. Select one or more **TEXT** or **MTEXT** objects, or run `TEXTFRAME` (or its alias `ENCASE`) first and select them when prompted.
2. Choose a shape and adjust the options in the dialog. The live preview updates as you change values.
3. Click **Apply Frame**.

If a selected text already has a frame, applying again updates that frame instead of creating a second one. This is also how you restyle an existing frame.

> [!TIP]
> `TEXTFRAMEFAST` frames the current selection (or the current space when nothing is selected) using the current style without opening the dialog. `TEXTFRAMEPRESETAPPLY` applies a saved preset immediately.

### Removing frames

Run `TEXTFRAMEREMOVE`, then select framed text or framed objects. The linked frame and its auxiliary entities (double outline, shadow, fill) are erased, and the link data is cleared. Unframed objects in the selection are ignored.

`TEXTFRAMEREMOVEALL` removes frames from the current space or every layout, depending on the keyword you choose.

### Hiding frames

`TEXTFRAMEHIDE`, `TEXTFRAMESHOW`, and `TEXTFRAMETOGGLE` control visibility of all Encase frames without deleting links. Hidden frames keep their links and resume auto-fitting when shown again.

---

## 🔁 Auto-fit

After a frame is created, edit the object normally. Changing the text height, contents, position, rotation, or width updates the frame automatically. Padding is stored as a multiple of the text height, so spacing grows and shrinks with the text.

- **Auto-fit requires Encase to remain loaded** in the current session. The link lives inside the drawing, so after reopening the drawing the reactor reconnects when Encase loads.
- `TEXTFRAMERELOAD` reconnects links and rebuilds missing frames in the current space on demand.
- `TEXTFRAMERELOADALL` does the same for model space and every layout.
- `TEXTFRAMERUNLOAD` removes the Encase reactors while leaving frames and links in the drawing.
- Erasing a linked object removes its frame automatically.

> [!NOTE]
> Linked group members refresh their shared frame; linked arbitrary objects refresh like linked text. If a drawing was modified programmatically in another layout, activate that layout and run `TEXTFRAMERELOAD` or run `TEXTFRAMERELOADALL`.

---

## ↔️ Manual resizing

Select a framed object's main outline and use grip editing or `STRETCH` to change its size. Encase detects the edit and rebuilds the frame at the new outer bounds while keeping the selected shape's true geometry: Pill stays a stadium, Rounded keeps rounded corners, Chamfer/Tag/Callout recalculate their details, Cloud recomputes its scallops, and Ellipse/Circle remain native curves. Double outlines, shadows, and fills follow the resized frame.

- Manual extra size is remembered as side deltas relative to the auto-fitted text frame, so later text edits and auto-fit refreshes keep the expansion around the new text size.
- Applying a style explicitly (`TEXTFRAME`, `ENCASE`, `TEXTFRAMERESTYLE`, `TEXTFRAMEMATCH`, `TEXTFRAMEPRESETAPPLY`, `TEXTFRAMEOBJECT`, or a frame manager edit) resets the frame to its normal auto-fitted size.
- Resize the main outline; the outer, shadow, and fill entities are auxiliary and follow it.
- Cloud frames keep 2-9 scallops per edge. Extremely thin aspect ratios beyond 9:1 cannot be represented exactly and settle at the minimum reachable span.

---

## 🎛️ Dialog options

| Option | Description |
| --- | --- |
| **Frame shape** | Nine outline styles: Rectangle, Rounded rectangle, Chamfered rectangle, Pill, Ellipse, Circle, Tag, Cloud, Callout. Rounded, Chamfer, Tag, Cloud, and Callout expose the detail control. |
| **Padding** | Space around the text as a multiple of text height (default `0.35`). `0` removes the extra padding; shapes that cannot follow the box exactly (Ellipse, Circle) grow just enough to keep the text inside. |
| **Per-side padding** | Sets left, right, top, and bottom padding independently. |
| **Absolute (drawing units)** | Interprets padding and the outer gap as drawing units instead of multiples of text height. Shadow offsets are always drawing units. Values are stored with the source unit and converted automatically when the drawing unit changes. |
| **Shape detail** | Corner radius, chamfer size, point depth, scallop size, or callout tail length, depending on the selected shape. |
| **Color** | A standard AutoCAD Color Index from the palette, or **ByLayer**. |
| **Line weight** | A standard line weight in millimetres, or **ByLayer**. |
| **Linetype / LT scale** | Optional frame linetype and its linetype scale. |
| **True color** | Optional 24-bit color that overrides the ACI color. |
| **Transparency** | Frame transparency from `0` (opaque) to `90` percent. |
| **Double frame** | Adds a second outline at the configured gap. |
| **Shadow** | Adds an offset shadow outline; X and Y offsets are in drawing units. |
| **Background** | `None`, solid fill, wipeout mask, pattern hatch, or gradient fill behind the frame. |
| **Fill color** | Color for solid, pattern, and gradient backgrounds. |
| **Pattern name / scale / angle** | Pattern hatch name (default `ANSI31`), scale (default `1.0`), and angle in degrees (default `0.0`). |
| **Gradient name** | Gradient fill preset (default `LINEAR`) plus pattern angle. |
| **Match text rotation** | Rotates the frame with the text object. |
| **Use the text object's layer** | Places the frame on the same layer as its text. Clear it to use the **Frame layer** field instead. |
| **Frame layer** | Target layer when the text layer is not used. The layer is created if it does not exist. |
| **Lock frame layer** | Forces frames onto `TEXT-FRAME-LOCK` and locks that layer. Encase temporarily unlocks it for its own updates. |
| **Auto-frame new text** | Frames text created by subsequent commands, using matching smart rules when present. |
| **Anno refresh** | Rebuilds frames when `CANNOSCALE`, `ANNOALLVISIBLE`, or `DIMSCALE` changes. |
| **Extended objects** | Also accepts `ATTRIB`, `ATTDEF`, `ACAD_TABLE`, `MULTILEADER`, and `INSERT` selections. |
| **Presets** | Save, load, delete, list, and apply named styles in `%APPDATA%\TextFramer\presets.ini`. |
| **Set as drawing default** | Stores a default style in the drawing with `vlax-ldata` under `ENCASE` / `DEFAULT`. |
| **Frame manager** | Lists linked frames with their target and lets you select, restyle, refresh, or remove each one, in the current space or all layouts. |

### Spacing and units

Encase detects the drawing unit from `INSUNITS`, falling back to `MEASUREMENT` for unitless drawings. In absolute mode, values are stored with the source unit and converted when the drawing unit changes, so a style keeps its physical size when reused in another drawing. The dialog shows and accepts sizes in the current drawing unit.

### Background fill modes

| Mode | Behavior |
| --- | --- |
| **None** | No fill entity. |
| **Solid fill** | Hatch filled with the selected fill color. |
| **Wipeout mask** | Uses the `WIPEOUT` command for polyline frames; falls back to a hatch elsewhere. Native ellipse and circle frames always use a hatch path. |
| **Pattern hatch** | Uses the ActiveX hatch engine with the configured pattern name, scale, and angle. When only the `entmake` path is available it uses a generic 45-degree line pattern scaled and rotated by those settings. |
| **Gradient fill** | Uses the ActiveX gradient engine with the configured gradient name, angle, and a contrasting second color derived from the fill color. Falls back to a solid hatch if the host cannot create a gradient. |

> [!NOTE]
> Editing or exploding a frame removes its fill. Fill entities are tracked as auxiliary handles on the owner and are repaired by re-applying the frame or running `TEXTFRAMECLEAN`.

---

## 🧠 Smart auto-frame rules

When **Auto-frame new text** is on, `TEXTFRAMEAUTORULE` (alias `TEXTFRAMERULES`) can choose a style preset from a new text's layer and text style.

- **Add** — enter a layer pattern, a text-style pattern, and a preset name. Blank patterns default to `*`; a blank preset keeps the current style.
- **List** — show the saved rules.
- **Delete** / **Clear** — remove one or all rules.

Rules are checked in order and the first match wins. Patterns use `wcmatch` wildcards and are case-insensitive; comma lists and `~` negation are supported.

```text
TEXTFRAMEPRESET        Save a preset named "Note" first
TEXTFRAMEAUTORULE      Add → layer: NOTE* | style: * | preset: Note
                       Add → layer: * | style: Title | preset: (blank = current style)
TEXTFRAMERULES         List the rules
```

Rules are stored as `AutoRule=` lines in `%APPDATA%\TextFramer\lisp-settings.ini`.

---

## 👯 Group frames

`TEXTFRAMEGROUP` frames two or more selected text objects with one shared frame.

- One selected text becomes the **primary owner** of the frame.
- Other members carry group membership XData (`TEXTFRAMER_GROUP`) and have no individual frames.
- Editing any member refreshes the shared frame around the union of all members.
- Restyling a member restyles the shared frame.
- Removing a member with `TEXTFRAMEREMOVE` removes it from the group, clears its membership, and refreshes the frame around the remaining members.
- `TEXTFRAMEUNGROUP` dissolves a group and restores individual frames for the primary and all members.
- Grouping requires ungrouped text; ungroup an existing group first.

> [!TIP]
> Run `TEXTFRAMECLEAN` if a group frame looks stale — it validates membership, drops erased members, and rebuilds broken group frames.

---

## 🧰 Frame any object

`TEXTFRAMEOBJECT` frames arbitrary CAD objects with the current style: lines, arcs, circles, polylines, splines, blocks, and other drawable entities.

- The object's bounding box is used as the target.
- Flat objects such as horizontal lines get a thin visible body (`max(height * 0.05, 0.1)`) so every shape produces a valid outline.
- Already-framed objects can be selected to refresh them.
- Frame entities themselves are rejected.
- Linked objects behave like linked text for `TEXTFRAMEREMOVE`, `TEXTFRAMEREMOVEALL`, `TEXTFRAMECLEAN`, `TEXTFRAMERELOAD`, `TEXTFRAMERELOADALL`, and the auto-fit reactors.
- Non-text targets use the entity type as their content label and have no text height, so proportional spacing falls back to a sensible fraction of the object's local size.

> [!NOTE]
> For rotated or nested blocks, the bounding box comes from the host and may be larger than the visible object. Run `TEXTFRAMERELOAD` or re-apply after major block edits.

---

## 🪄 Copied frames and repair

Copied text keeps the source link until it is edited or framed. If the frame entity was copied together with the text:

1. `TEXTFRAMECLEAN` scans frames and linked objects, finds orphan frames whose owner no longer points back at them, and pairs each copied orphan with a copied object by bounding-box containment or proximity.
2. It rewrites the owner and link handles, rebuilds the frame, and attaches the reactor.
3. The original frame is never moved by a copy.

The same clean pass removes orphan frames, rebuilds broken links, and cleans stale group membership. You can also delete the copied frame manually or re-apply `TEXTFRAME` on the copy.

---

## ⚡ Presets, quick apply, and defaults

- `TEXTFRAMEPRESET` saves, loads, deletes, lists, and applies named styles.
- `TEXTFRAMEPRESETAPPLY` applies a saved preset immediately, optionally to a selection, without opening the dialog.
- `TEXTFRAMEPRESET` → **Apply** does the same from inside the preset menu.
- `TEXTFRAMEDEFAULT` saves, clears, or uses a per-drawing default style. The drawing default is applied when `TextFramer.lsp` loads, or on demand with **Use**; saving a default does not change the current session style immediately.
- `TEXTFRAMEMATCH` copies the style of a selected framed object to other selected objects.
- `TEXTFRAMERESTYLE` applies a new style to every frame in the current space.

Named presets are stored in `%APPDATA%\TextFramer\presets.ini` as tab-separated name and encoded style lines.

---

## 🧹 Cleanup, reload, and diagnostics

| Command | Use it when |
| --- | --- |
| `TEXTFRAMECLEAN` | Orphan frames exist, links are broken, copied frames need repair, or groups look stale. |
| `TEXTFRAMERELOAD` | Reconnect links and rebuild missing frames in the current space. |
| `TEXTFRAMERELOADALL` | Reconnect links in model space and every layout. |
| `TEXTFRAMEBATCH` | Frame every supported object in model space and every layout with the current style. |
| `TEXTFRAMESTATUS` | Print current style, pattern/gradient details, flags, update summary, and linked-frame count. |
| `TEXTFRAMEDIAG` | Print units, style, background, per-space linked/missing/orphan counts, reactor counts, rules, presets, and update status. |

```text
TEXTFRAMEDIAG
TEXTFRAMECLEAN
TEXTFRAMERELOADALL
```

---

## 🗃️ Settings files

| File | Contents |
| --- | --- |
| `%APPDATA%\TextFramer\lisp-settings.ini` | Session style (`Options=`), auto-frame flag (`AutoFrameNew=`), annotation refresh (`AnnoRefresh=`), hidden frames (`FramesHidden=`), extended objects (`Extended=`), smart rules (`AutoRule=`), and update settings (`UpdateFeed=`, `UpdateTarget=`, `AutoUpdate=`). |
| `%APPDATA%\TextFramer\presets.ini` | Named presets as tab-separated name and encoded style lines. |
| `%APPDATA%\TextFramer\settings.ini` | .NET edition settings. |
| `%TEMP%\TextFramer\TextFramer.dcl` | Dialog generated from the embedded DCL block each time the dialog opens. |
| Drawing LData `ENCASE` / `DEFAULT` | Optional per-drawing default style. |

No registry access is used. The update settings are described in **[UPDATES.md](UPDATES.md)**.

---

## 🧷 Notes and limitations

- One frame is kept per standalone framed object. Grouped texts share one frame owned by the group primary.
- Text inside block definitions is skipped; explode the block or frame the text in model/paper space. Use `TEXTFRAMEOBJECT` to frame the block reference itself.
- Frames are native entities but not native associative objects; auto-fit is provided by Encase reactors and needs Encase loaded.
- Existing frames are matched by their stored handle. If a frame is deleted manually, applying again creates a new one and clears the stale link.
- AutoLISP refreshes linked objects only in the space being edited. Use `TEXTFRAMERELOADALL` for other layouts.
- New frames are moved to the bottom of the draw order. Existing drawings from older versions may still have frames above geometry; run `TEXTFRAMERELOAD` or re-apply.
- Table, multileader, and block-reference framing uses host-provided extents and is experimental. Rotated or nested content may produce a frame larger than the visible object.
- Manual frame resizing with canonical shape rebuild is an AutoLISP feature; .NET frames keep their classic auto-fit behavior.
- Framing an `ATTRIB` directly links the attribute, not its parent block; moving the block does not move that frame automatically. Run `TEXTFRAMERELOAD` or re-apply.
- Load either edition in a session, never both.
- Native ellipse/circle frames, bulged polylines, Callout, and the extended automation features are AutoLISP-only. The .NET edition still emits `LWPOLYLINE` frames for its classic eight shapes and does not read the `UNIT` option.

---

<p align="center">
  <a href="README.md">← Documentation index</a> · <a href="COMMANDS.md">Command reference →</a>
</p>
