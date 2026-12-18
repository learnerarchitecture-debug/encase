# 🎭 Shapes & Native Entities

The AutoLISP edition does not draw every outline as a generic polyline. Each shape is mapped to the CAD entity that represents it best.

| # | Shape | Native entity | Live update path |
| :-: | --- | --- | --- |
| 0 | **Rectangle** | `LWPOLYLINE` (straight segments) | In-place ActiveX vertex update when vertex count matches. |
| 1 | **Rounded rectangle** | `LWPOLYLINE` with quarter-circle bulges | In-place ActiveX update including DXF group 42 bulges. |
| 2 | **Chamfered rectangle** | `LWPOLYLINE` (straight, eight vertices) | In-place ActiveX update when vertex count matches. |
| 3 | **Pill** | `LWPOLYLINE` with semicircular end bulges | In-place ActiveX update including bulges. |
| 4 | **Ellipse** | Native `ELLIPSE` | In-place `entmod` update of center, major axis, and ratio. |
| 5 | **Circle** | Native `CIRCLE` | In-place `entmod` update of center and radius. |
| 6 | **Tag** | `LWPOLYLINE` (straight, clipped corner) | In-place ActiveX update. |
| 7 | **Cloud** | `LWPOLYLINE` with outward semicircular bulges | In-place ActiveX update; scallops recalculated from the outline size and detail amount, and solved count-by-count for manual resizes. |
| 8 | **Callout** | `LWPOLYLINE` (straight, seven vertices) | In-place ActiveX update; tail angle and length follow the text box and detail amount. |

> [!NOTE]
> The .NET edition emits closed `LWPOLYLINE` frames for all eight of its classic shapes (no Callout). The native entity mapping is an AutoLISP-only feature.

---

## 📐 How a shape is built

Each layout produces a **profile**:

```lisp
(kind points vertices ellipse circle segments)
```

| Field | Meaning |
| --- | --- |
| `kind` | `"POLYLINE"`, `"ELLIPSE"`, or `"CIRCLE"`. |
| `points` | Dense world-space boundary (2D points) used for fills, previews, bounds, and geometry signatures. |
| `vertices` | `(x y bulge)` world-space vertices for polyline profiles. |
| `ellipse` | `(center major ratio)` for ellipse profiles. |
| `circle` | `(center radius)` for circle profiles. |
| `segments` | Arc tessellation density used to expand bulges into `points`. |

The dense `points` list makes fills, bounds, previews, and change detection independent of entity type, while `vertices` / `ellipse` / `circle` feed native entity creation and updates.

### Padding and offset rules

- Padding is normally a multiple of the text height; per-side padding and absolute drawing-unit padding are also supported.
- Non-uniform left/right and top/bottom padding shifts the shape's center without moving the text.
- Ellipse and Circle profiles grow until the text box has visible clearance inside the curve.
- Flat geometry (for example a horizontal line framed with `TEXTFRAMEOBJECT`) receives a thin visible body: `max(local-height * 0.05, 0.1)` or `max(local-width * 0.05, 0.1)`.

---

## 🌀 Bulges and tessellation

Rounded corners and Pill ends use quarter-circle bulges of:

```text
tan(π / 8) ≈ 0.4142135623730951
```

Cloud scallops are semicircles on a counter-clockwise outline, so each vertex uses a bulge of `1.0` and bulges outward.

To convert a bulge to points, Encase computes the included angle:

```text
theta = 4 * atan(bulge)
```

It then derives the arc center, radius, start angle, and interpolates `segments` points along the arc. Polyline profiles default to 8 segments per arc; Cloud uses 7. Fill and geometry-signature points come from this tessellated boundary.

### Shape details

- **Rounded rectangle** — corner radius is limited by the smaller half-dimension and by the available detail padding, then scaled by the **Shape detail** percentage.
- **Pill** — rounded ends use the full available half-height radius, independent of the detail percentage.
- **Chamfered rectangle** — corner cuts scale from the detail percentage and padding.
- **Tag** — corner notch size is clamped so the outline remains valid on small boxes.
- **Cloud** — bump size is derived from the smaller dimension and detail percentage; edge counts are clamped between 2 and 9 scallops per side.
- **Callout** — tail length scales from the smaller half-dimension and detail percentage; the tail sits on the bottom edge and rotates with the frame when **Match text rotation** is enabled.

---

## ↔️ Manual resizing

When you stretch the main frame with grips or the `STRETCH` command, Encase records how far each local side moved from the auto-fitted frame and rebuilds the native outline at the new bounds instead of scaling its vertices.

- **Rectangle, Rounded, Chamfer, Pill, Tag** - rebuilt from the new half-width and half-height. Pill always uses full semicircular ends; Rounded, Chamfer, and Tag recalculate their details from padding and the Shape detail percentage.
- **Ellipse / Circle** - Ellipse updates its native axes to the new bounds; Circle keeps a single radius based on the average of the new width and height.
- **Callout / Cloud** - Callout solves its base rectangle for the requested bounds including the tail. Cloud evaluates scallop counts 2-9 per edge, chooses the count whose semicircle size best matches the detail rule, and solves the base rectangle so the real bulged outline matches the requested bounds. Aspect ratios beyond 9:1 cannot be reached with at most nine scallops per side; Encase falls back to a valid cloud at the minimum reachable span for the longer side.
- Manual size is stored as four side deltas in `TEXTFRAMER_AUX` under `MANUAL`, so later text changes keep it as extra space around the auto-fit base. Applying a style explicitly (`TEXTFRAME`, restyle, match, preset apply, frame any object, or manager edit) clears it.

---

## 🧱 Native entity details

### `LWPOLYLINE`

- Created with `entmake` / ActiveX fallback.
- Vertices carry `(x y bulge)`; straight shapes use `0.0` bulges.
- Closed flag set, layer/color/lineweight/true color/transparency/linetype applied consistently.
- Updated in place through ActiveX when the vertex count is unchanged; otherwise recreated and auxiliary fill handles rebuilt.

### `ELLIPSE`

- Created with envelope data `(0 . "ELLIPSE")`, center in group 10, major axis vector in group 11, minor-to-major ratio in group 40, and closed parameter range `0..2π`.
- Updated in place with `entmod` when center, axis, or ratio changes.
- Hatch fill uses the tessellated `points` boundary for the fill entity, not a wipeout.

### `CIRCLE`

- Created with envelope data `(0 . "CIRCLE")`, center in group 10, radius in group 40.
- Updated in place with `entmod`.
- Like ellipses, circle frames use a hatch fill instead of a wipeout mask.

---

## 🎨 Fills and native shapes

| Background mode | Polyline frames | Ellipse / Circle frames |
| --- | --- | --- |
| Solid | Hatch boundary from `points` | Hatch boundary from `points` |
| Wipeout mask | `WIPEOUT` command (fallback to hatch) | Hatch only |
| Pattern hatch | ActiveX `AddHatch` with pattern name/scale/angle; `entmake` fallback uses generic 45° lines | Same hatch path |
| Gradient fill | ActiveX gradient hatch with name/angle; falls back to solid hatch | Same hatch path |

Fill signatures include the pattern name, scale, angle, and gradient name, so changing those options rebuilds the fill even when the frame outline itself did not change.

---

## 🔗 Shape indices in links

The XData link stores the shape index as the third pipe-separated field:

```text
T1|<frame-handle>|shape|padding|amount|matchrot|color|lw|uselayer|layer
```

Older drawings keep working because indices `0..7` match the classic .NET shape list; index `8` is **Callout**.

---

<p align="center">
  <a href="README.md">← Documentation index</a> · <a href="AUTOMATION.md">Automation & internals →</a>
</p>
