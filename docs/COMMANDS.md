# ⌨️ Command Reference

All commands below belong to the **AutoLISP edition** unless marked otherwise. The .NET edition provides only `TEXTFRAME`, `TEXTFRAMEREMOVE`, `TEXTFRAMERELOAD`, and `TEXTFRAMERUNLOAD`.

> [!TIP]
> Run `TEXTFRAMEHELP` in CAD to print a compact command summary at the command line.

---

## 🎨 Framing

| Command | Aliases | What it does |
| --- | --- | --- |
| `TEXTFRAME` | `ENCASE` | Select text and open the frame dialog. Re-applying restyles existing frames. |
| `TEXTFRAMEALL` | — | Frame every eligible object in the current space or all layouts with the current style. Prompts for scope. |
| `TEXTFRAMEFAST` | — | Frame the selection, or the current space when nothing is selected, without opening the dialog. |
| `TEXTFRAMEOBJECT` | — | Frame any selected CAD objects (lines, arcs, circles, polylines, splines, blocks, and more) with the current style. |
| `TEXTFRAMEBATCH` | — | Frame every supported object in model space and every layout with the current style. |
| `TEXTFRAMEGROUP` | — | Group two or more texts under one shared frame. |
| `TEXTFRAMEUNGROUP` | — | Split a group back into individual frames. |

### Selection behavior

- `TEXTFRAME` uses an implied selection when supported; otherwise prompts you to select text.
- Extended types (`ATTRIB`, `ATTDEF`, `ACAD_TABLE`, `MULTILEADER`, `INSERT`) are accepted only when **Extended objects** is enabled or when enabled with `TEXTFRAMEEXTENDED`.
- `TEXTFRAMEOBJECT` rejects Encase frame entities and accepts already-linked objects for refresh.
- Group operations require text that is not already part of a group.

---

## 🧹 Removal and refresh

| Command | What it does |
| --- | --- |
| `TEXTFRAMEREMOVE` | Select framed objects and remove their frames. Unframed selections are ignored. Removing a group member detaches it from the group and refreshes the shared frame. |
| `TEXTFRAMEREMOVEALL` | Remove every Encase frame and link in the current space or all layouts. Prompts for scope. |
| `TEXTFRAMERELOAD` | Reconnect links in the current space and rebuild missing frames. |
| `TEXTFRAMERELOADALL` | Reconnect and rebuild links in model space and every layout. |
| `TEXTFRAMECLEAN` | Remove orphan frames, repair broken links and copied frames, and clean group membership in all layouts. |
| `TEXTFRAMERUNLOAD` | Remove the Encase LISP reactors without deleting frames or links. |

---

## ↔️ Manual resizing

Grip or `STRETCH` a frame's main outline to size it manually. Encase rebuilds the canonical shape at the new bounds and preserves the manual expansion through text auto-fit. Commands that apply a style explicitly - `TEXTFRAME`/`ENCASE`, `TEXTFRAMERESTYLE`, `TEXTFRAMEMATCH`, `TEXTFRAMEPRESETAPPLY`, `TEXTFRAMEOBJECT`, and frame manager edits - reset the frame to the auto-fitted base.

---

## 🖌️ Style and appearance

| Command | What it does |
| --- | --- |
| `TEXTFRAMERESTYLE` | Apply a new style to every frame in the current space. |
| `TEXTFRAMEMATCH` | Copy the style of a selected framed object to other selected objects. |
| `TEXTFRAMEHIDE` | Hide all Encase frames without deleting links. |
| `TEXTFRAMESHOW` | Show hidden Encase frames. |
| `TEXTFRAMETOGGLE` | Toggle frame visibility. |
| `TEXTFRAMEAUTO` | Toggle automatic framing of new text. |
| `TEXTFRAMEAUTORULE` / `TEXTFRAMERULES` | Add, list, delete, or clear layer/text-style auto-frame rules. |
| `TEXTFRAMEANNO` | Toggle refresh when annotation scale variables change. |
| `TEXTFRAMEEXTENDED` | Toggle table, multileader, attribute, and block-reference coverage. |
| `TEXTFRAMEPRESET` | Save, load, delete, list, or apply named styles. |
| `TEXTFRAMEPRESETAPPLY` | Apply a saved preset immediately without opening the dialog. |
| `TEXTFRAMEDEFAULT` | Save, clear, or use the per-drawing default style. |
| `TEXTFRAMEMANAGER` | Open the frame manager dialog; browse, select, restyle, refresh, or remove frames in the current space or all layouts. |

---

## 🩺 Diagnostics and updates

| Command | What it does |
| --- | --- |
| `TEXTFRAMEDIAG` | Print units, active space, style, background, per-space linked/missing/orphan counts, reactor counts, rules, presets, and update status. |
| `TEXTFRAMESTATUS` | Print current style, pattern/gradient details, flags, update summary, and linked-frame count. |
| `TEXTFRAMEUPDATE` | Check, apply, inspect, or configure plugin updates from the built-in channel or a custom update source. |
| `TEXTFRAMEHELP` | Print a command summary. |
| `TEXTFRAMERTEST` | Run the in-CAD self-test after loading `tests/TextFramer.Selftest.lsp`. |

### `TEXTFRAMEUPDATE` keywords

| Keyword | Action |
| --- | --- |
| **Check** | Read the update source, compare build numbers, validate the payload, and stage a newer build. |
| **Apply** | Write the staged build to the target, keeping `<target>.bak`. |
| **Status** | Show update channel, target file, check-at-load state, staging state, and last message. |
| **Feed** | Set a custom HTTP(S)/file source, disable updates with `NONE`, or restore the built-in channel with `DEFAULT`. |
| **Target** | Set or clear the target LISP file path; a folder path is completed to `TextFramer.lsp`. |
| **Auto** | Turn check-at-load on or off (also supports toggle). |

See **[UPDATES.md](UPDATES.md)** for the full update workflow.

---

## 🔧 .NET edition commands

| Command | What it does |
| --- | --- |
| `TEXTFRAME` | Select text and open the frame dialog. Re-applying restyles existing frames. |
| `TEXTFRAMEREMOVE` | Select framed text and remove its frames. |
| `TEXTFRAMERELOAD` | Reconnect links in the current space and rebuild missing frames. |
| `TEXTFRAMERUNLOAD` | Remove reactors without deleting frames. |

---

## 💡 Worked examples

### Frame new notes automatically by layer

```text
TEXTFRAMEPRESET
  Save the current style as: NoteBox

TEXTFRAMEAUTORULE
  Add
  Layer pattern: NOTE*
  Text style pattern: *
  Preset: NoteBox

TEXTFRAMEAUTO
  On
```

New text on any layer matching `NOTE*` receives the `NoteBox` style.

### Wrap a heading and two notes in one frame

```text
TEXTFRAMEGROUP
  Select the three text objects
```

Later, restyle any member with `TEXTFRAMERESTYLE` or split with `TEXTFRAMEUNGROUP`.

### Frame a logo block and a revision line

```text
TEXTFRAMEOBJECT
  Select the block reference and line

TEXTFRAMEDIAG
  Confirm linked count and zero orphans
```

### Recover after copying text and frames

```text
TEXTFRAMECLEAN
TEXTFRAMERELOADALL
```

`TEXTFRAMECLEAN` pairs copied orphan frames with their copied owners, rewrites links, rebuilds frames, and clears stale group membership.

### Apply a saved preset to one selection

```text
TEXTFRAMEPRESETAPPLY
  Preset name: CalloutBox
  Select objects (or press Enter to use implied selection)
```

---

## 🧭 Command availability matrix

| Command group | AutoLISP | .NET |
| --- | :-: | :-: |
| Frame/remove/reload/unload core | ✅ | ✅ |
| Dialog with extended options | ✅ | Classic options only |
| Smart rules, groups, frame-any-object | ✅ | — |
| Presets, quick apply, drawing default, manager, batch | ✅ | — |
| Diagnostics and built-in updates | ✅ | — |

---

<p align="center">
  <a href="README.md">← Documentation index</a> · <a href="SHAPES.md">Shapes →</a>
</p>
