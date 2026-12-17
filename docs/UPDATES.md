# 🔄 Updates

Encase can keep itself current from a configured update source. The AutoLISP edition ships with a **built-in update channel** and check-at-load enabled, but it never replaces anything on its own — updates are staged for review and applied only when you confirm.

> [!NOTE]
> The built-in update channel is an ordinary update source behind the scenes. You can keep it, replace it with a custom HTTP(S) address or local file, disable checking, or restore the built-in channel at any time with `TEXTFRAMEUPDATE`.

---

## 🚦 Quick tour

```text
TEXTFRAMEUPDATE
```

| Keyword | Action |
| --- | --- |
| **Check** | Read the update source, compare the remote build with the loaded build, validate the payload, and stage a newer build in memory. |
| **Apply** | Write the staged build to the target file, keeping a `.bak` backup of the old file. |
| **Status** | Show the update channel, target file, check-at-load state, staged update, and last result. |
| **Feed** | Set a custom URL or file path, disable updates with `NONE`, or restore the built-in channel with `DEFAULT`. |
| **Target** | Set the target `TextFramer.lsp` path (a folder path is completed to `TextFramer.lsp`), or clear it with `NONE`. |
| **Auto** | Turn check-at-load on or off (`On`, `Off`, or `Toggle`). |

### Typical update flow

1. Load Encase as usual. If a newer build exists and **Auto** is on, the banner or notice reports that an update is staged:

   ```text
   Encase: update 2026.12.18.1 is available (current build 2026.12.17.1). Run TEXTFRAMEUPDATE Apply.
   ```

2. Run `TEXTFRAMEUPDATE` → **Apply** (or **Check** then **Apply**).
3. After **Apply** succeeds, run:

   ```text
   TEXTFRAMERUNLOAD
   ```

4. Reload `lisp/TextFramer.lsp` (or restart the host).
5. Run `TEXTFRAMERELOAD` to reconnect existing frames.

---

## ⚙️ How check-at-load works

- On load, `tf-bootstrap` loads settings, presets, and the drawing default, reconnects the current space, then calls `tf-update-bootstrap`.
- If **Auto** is on and an effective update source exists, Encase performs a background-style check with short COM timeouts.
- Check failures (offline, timeout, unreadable source) are silent at load; open `TEXTFRAMEUPDATE Status` or run **Check** to see the message.
- If a newer valid build is staged, Encase prints the staged notice.
- Nothing is applied automatically. **Apply** is always an explicit action.

Turn automatic checking off without disabling the channel:

```text
TEXTFRAMEUPDATE → Auto → Off
```

Or disable updates entirely:

```text
TEXTFRAMEUPDATE → Feed → NONE
```

Restore the built-in channel and re-enable checking:

```text
TEXTFRAMEUPDATE → Feed → DEFAULT
TEXTFRAMEUPDATE → Auto → On
```

---

## 🌐 Update source formats

An update source may be:

1. **A complete Encase LISP file** — build number is parsed from `*tf-build*`.
2. **A small manifest** with `Key=Value` lines — typically:

   ```text
   Version=2026.12.18.1
   URL=https://example.invalid/encase/TextFramer.lsp
   ```

   `PAYLOAD=` is accepted as an alias for `URL=`. The URL/path points at the LISP payload.

Sources can be `http://`, `https://`, or local file paths. The built-in update channel serves a manifest that points at the current LISP release file.

> [!TIP]
> For testing, point **Feed** at a local file containing a newer build (the self-test does this with a temporary `9999.1.1` payload) and point **Target** at a temporary copy of `TextFramer.lsp`.

---

## 🛡️ Validation before staging

Before a payload can be staged, Encase requires all of the following:

1. **Valid version** — dotted numeric build number; no leading/trailing dots, no `..`.
2. **Newer than loaded** — numeric segment comparison against `*tf-build*`; equal or older builds report “up to date”.
3. **Recognizable Encase LISP** — contains `*tf-build*` and `(defun c:TEXTFRAME`.
4. **Balanced LISP** — parentheses balance while ignoring string contents, escapes, and `;` comments. Unterminated strings or negative depth are rejected.

If any check fails, the staged update is cleared and a clear message explains why.

---

## 💾 Applying an update

`tf-update-apply` performs a careful replace:

1. If nothing is staged, it runs **Check** first.
2. Resolves the target path:
   - explicit **Target** if set;
   - otherwise `(findfile "TextFramer.lsp")` — if the host cannot find it, configure **Target** once with `TEXTFRAMEUPDATE → Target`.
3. Writes the payload to `<target>.new`.
4. If the target exists, copies it to `<target>.bak` (replacing an older backup).
5. Deletes the old target and renames `<target>.new` into place.
6. If rename fails, restores the old target from `<target>.bak` and reports that the update was not applied.

On success it clears the staged update and prints the target path plus the reload instructions.

> [!IMPORTANT]
> After a successful apply, the running CAD session still has the old LISP code loaded. Always run `TEXTFRAMERUNLOAD`, reload the LISP file, then run `TEXTFRAMERELOAD`.

---

## 🗃️ Settings

Update settings are stored in `%APPDATA%\TextFramer\lisp-settings.ini`:

| Line | Meaning |
| --- | --- |
| `UpdateFeed=` | Active source URL/path, or `NONE` when disabled. A blank or missing line falls back to the built-in update channel. |
| `UpdateTarget=` | Explicit target LISP file path; blank means “auto-detect via `findfile`”. |
| `AutoUpdate=` | `1` check at load, `0` do not check at load. |

`TEXTFRAMEUPDATE Status`, `TEXTFRAMESTATUS`, and `TEXTFRAMEDIAG` show a summary of the update state. The built-in channel is displayed by name in status output; custom sources show their URL/path.

---

## 🧯 Troubleshooting updates

| Symptom | What to check |
| --- | --- |
| `Update checks are disabled` | Feed is set to `NONE`. Run `TEXTFRAMEUPDATE → Feed → DEFAULT` or enter a custom source. |
| `Could not read the update source` | Verify the URL/file is reachable, the URL scheme is `http://` or `https://`, and network access is allowed. Try `Check` and inspect `Status`. |
| `The update source did not report a valid build number` | The source is neither an Encase LISP file nor a manifest with a valid `Version=` line. |
| `The update source did not return a readable Encase LISP file` | The manifest `URL`/`PAYLOAD` did not point to a valid Encase LISP file. |
| `The update source returned an incomplete Encase LISP file` | Parentheses/strings/comments failed the balance check; the file was truncated or corrupted. |
| `No update target is configured` or target not found | Run `TEXTFRAMEUPDATE → Target` and point at the loaded `TextFramer.lsp` (or its folder). |
| `Could not back up the current update target` | The target folder may be read-only or locked by another process. Close editors/AV locks and retry. |
| `Could not replace the update target file` | The previous file was preserved. Check permissions and whether the file is open in another program. |
| Update applied but CAD still runs the old build | Run `TEXTFRAMERUNLOAD`, reload `TextFramer.lsp`, and confirm the banner shows the new build. |

---

## 🧪 Self-test coverage

The in-CAD self-test checks pure update helpers without network access:

- version validity and numeric comparison;
- version parsing from LISP source and manifests;
- manifest `URL` parsing and LISP payload detection;
- balanced-LISP validation with strings and comments;
- built-in channel resolution, disabled sentinel, custom source, and blank fallback;
- local-file staging, apply to a temporary target, `.bak` creation, and `.new` cleanup.

Network update checks are intentionally left interactive so a host without internet access never fails the self-test.

---

<p align="center">
  <a href="README.md">← Documentation index</a> · <a href="DEVELOPMENT.md">Development →</a>
</p>
