# Godot Web Export — Quick Reference

Last verified: 2026-11-21 (official 4.7 docs, pages listed under Sources; project spikes of 2026-11-08 and 2026-11-09) | Engine: Godot 4.7

Scope: the Web platform export (HTML5/Wasm) — threading, `JavaScriptBridge`,
`user://` persistence, and the limits of Safari on iOS. Tags: **[D]** = official
Godot 4.7 docs, **[P]** = measured in a project spike on a real iPhone,
**[Q]** = read in the Godot 4.7.2 source during a spike, **UNVERIFIED** = neither.

## What Changed Since ~4.3 (LLM Cutoff)

### 4.3 Changes (edge of training data, often missing)
- **Single-threaded export exists and is the default way to export for the
  Web.** It needs no `SharedArrayBuffer` and therefore no cross-origin isolation
  headers. It is slower than the threaded export; the docs give no figure, and
  say it "works very well on macOS and iOS". **[D]** (1)
- **Web audio uses the Web Audio API in `Sample` playback mode by default.**
  Low latency without threads, but no `AudioEffect`s, no reverb or Doppler, no
  procedural audio; positional audio may misbehave. `Stream` mode restores the
  full audio feature set at higher latency, worse without threads. **[D]** (1)

### 4.5–4.7 Changes
- **No Web-export-specific breaking changes** are listed in the 4.5, 4.6 or 4.7
  migration guides (see `../breaking-changes.md`). The 4.7 pages below were read
  on 2026-11-21.

## Current API Patterns

### Export preset (this project)
```ini
# export_presets.cfg, [preset.N.options] — as used by both spikes
variant/extensions_support=false   # GDExtension on Web needs a Web build of the extension + COOP/COEP
variant/thread_support=false       # single-threaded: no SharedArrayBuffer, no COOP/COEP headers
```
- Renderer: **Compatibility only** (WebGL 2.0). Forward+, Mobile and WebGPU do
  not run on the Web. **[D]** (1)
- Threaded export (`thread_support=true`) needs a secure context plus
  `Cross-Origin-Opener-Policy: same-origin` and
  `Cross-Origin-Embedder-Policy: require-corp`; without them the project does not
  start. **[D]** (1)
- Do not rename the exported files; serve `.wasm` as `application/wasm`, and
  compress `.wasm` and `.pck` on the server (gzip gets Wasm to about a quarter;
  Brotli pre-compression is also an option). **[D]** (1)
  Measured: `index.wasm` 39.5 MB raw, 9 MB gzip; Brotli not measured. **[P]** (6)
- The docs recommend a custom export template with unused engine features
  disabled for mobile targets. **[D]** (1)

### Secure context (HTTPS)
- The docs list only some features as needing HTTPS (threads, microphone,
  clipboard, gamepads); `localhost` is usually exempt. **[D]** (1)
- **On the iPhone the 4.7.2 build did not start at all over HTTP**, even
  single-threaded, and showed "Secure Context - Check web server configuration
  (use HTTPS)". Every test server needs HTTPS. **[P]** (6)

### Detecting the Web build
```gdscript
if OS.has_feature("web"):
    # JavaScriptBridge exists only here
    var window := JavaScriptBridge.get_interface("window")
```
- `web` is the documented tag. Sub-tags such as `web_ios` / `web_android` are
  **UNVERIFIED** — not on the 4.7 pages read; check before relying on them.

### JavaScriptBridge
Singleton, Web export only (official templates have it enabled). **[D]** (2)

| Method | Use |
|--------|-----|
| `eval(code, use_global_execution_context = false)` | Run JS. Returns number→`float`, boolean→`bool`, string→`String`, ArrayBuffer/TypedArray/DataView→`PackedByteArray`, anything else→`null` (3) |
| `get_interface(name)` | `JavaScriptObject` for a global (`window`, `console`, …) |
| `create_object(name, ...)` | JS `new name(...)` |
| `create_callback(callable)` | Wrap a `Callable` for JS |
| `download_buffer(buffer, name, mime)` | Offer a file download (save export) |
| `is_js_buffer(obj)` / `js_buffer_to_packed_byte_array(obj)` | Move binary data JS→GDScript |
| `force_fs_sync()` | Force the `user://` IndexedDB sync; only needed for code that writes without `FileAccess` |
| `pwa_needs_update()` / `pwa_update()` | PWA update; `pwa_update()` reloads **all** tabs |
| signal `pwa_update_available` | A waiting PWA update was detected |

```gdscript
# Correct: callback takes exactly ONE Array, and the reference is kept alive
var _on_complete_ref: JavaScriptObject

func _ready() -> void:
    _on_complete_ref = JavaScriptBridge.create_callback(_on_complete)
    var window := JavaScriptBridge.get_interface("window")
    window.meineBruecke.onComplete = _on_complete_ref

func _on_complete(args: Array) -> void:
    print("IndexedDB oncomplete: ", args)
```
```gdscript
# Wrong: callback stored in a local — it is freed and never called
func _ready() -> void:
    var cb := JavaScriptBridge.create_callback(_on_complete)   # dropped at end of _ready
# Wrong: callback signature without the single Array parameter — never called
func _on_complete() -> void:
    pass
```
- `download_buffer()` may be blocked unless it runs from a user interaction;
  several quick downloads can trigger permission prompts. Trigger save export
  from a tap. **[D]** (2)
- Larger JS (e.g. an IndexedDB bridge) is easiest loaded once via `eval` of a
  self-guarding IIFE or via the export option **Head Include**, which is inserted
  at the end of `<head>`. **[D]** (1, 5) Pattern used in Spike 3: `bruecke.gd`. **[P]**
- `JavaScriptBridge` code has no equivalent on other platforms: put it behind an
  interface with a fake implementation for headless tests. **[P]** (7)

### `user://` on the Web (IndexedDB)
- `user://` is a virtual filesystem persisted in IndexedDB. **[D]** (4) It is
  mounted at `/userfs`. **[Q]** (7)
- **`FileAccess.close()` does not confirm persistence.** It only flags
  `idb_needs_sync`; the sync starts in the next main-loop iteration and GDScript
  is not told when it finishes. **[Q]** (7) In Chromium all 4 `user://` entries
  were lost after a reload. **[P]** (7)
- Anything that must survive a closed tab (the save journal) goes to a **separate
  IndexedDB database written directly through `JavaScriptBridge`**, and counts as
  saved only after the transaction's `oncomplete`. iPhone: 10/10 kept after closing
  the tab right after `oncomplete`; ~2.4 ms per transaction. **[P]** (7)
- Persistence requires that the user allows site data (IndexedDB); private
  browsing prevents it. `OS.is_userfs_persistent()` can give false positives. **[D]** (1)

### Safari and iOS limits
| Limit | Consequence | Source |
|-------|-------------|--------|
| WebGL 2.0 on Safari has issues other browsers do not have | Test every build on the iPhone, not only in Chromium | **[D]** (1) |
| Background tab: `_process()` / `_physics_process()` stop | Simulation time must come from wall-clock catch-up, not from frame counts | **[D]** (1) |
| Fullscreen only from an input event; iPhone Safari cannot fullscreen a canvas at all | Lay out for the visible viewport | **[D]** (1), web reference (8) |
| Audio may be blocked until a tap / key press | Start audio after the first tap | **[D]** (1) |
| Touch indices are large arbitrary numbers (e.g. `-160538692`) | Remember the index on press; never assume `index == 0` | **[P]** (6) |
| `pagehide`: 0 of 68 writes kept; `visibilitychange` hidden: 8 of 74; `freeze`/`resume` never fire | Saving on leave is only a bonus; confirm important data earlier | **[P]** (7) |
| Safari tab and Home Screen app have **separate storage** | Moving a save from tab to app needs export/import | **[P]** (7) |
| `navigator.storage.persist()`: tab `false`, Home Screen app `true` | Long-term play only in the installed app | **[P]** (7) |
| 7-day deletion of script-writable storage in the tab | **UNVERIFIED** for this project; 8-day recheck from Spike 3 is pending | (7) |
| Rollback of aborted IndexedDB transactions in WebKit | **UNVERIFIED** (NOT SOURCEABLE); a data checksum guards half-written slots | `design/gdd/spielstand.md` |
| `OS.get_static_memory_usage()` returns 0 | No in-engine memory measurement on the Web | **[P]** (6) |
| No Web Inspector-free heap API in Safari | Memory budget needs its own measuring method (see `project.yaml` → `performance`) | UNVERIFIED |

### PWA / Home Screen
- A hand-written `manifest.json` with `display: standalone` was enough for the
  Home Screen app; Godot's PWA option was not needed. **[P]** (7)
- Godot's **Progressive Web App > Enable** adds icons, display mode, orientation and
  a service worker for offline start, and sets the COOP/COEP headers unless
  **Enable Cross Origin Isolation Headers** is turned off. The browser may evict the
  PWA cache when storage is low or the app is unused for long. **[D]** (1)
- Render-on-demand works on the Web: `application/run/low_processor_mode=true`
  drew 2 frames/s when idle and 60 FPS while dragging on the iPhone. **[P]** (6)

## Common Mistakes
- Turning on Thread Support without COOP/COEP headers — the build does not start
- Testing over plain HTTP on the iPhone — the build does not start
- Treating `FileAccess.close()` on `user://` as "saved"
- Relying on `pagehide`, `freeze` or `beforeunload` to save on iOS
- Keeping a `create_callback()` result in a local variable
- Callback functions without the single `Array` parameter
- Reading touch index 0 as "the first finger"
- Expecting the Safari tab's save to appear in the installed Home Screen app
- Using `OS.get_static_memory_usage()` to check memory on the Web

## Sources
1. https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html (read 2026-11-21)
2. https://docs.godotengine.org/en/4.7/classes/class_javascriptbridge.html (read 2026-11-21)
3. https://docs.godotengine.org/en/4.7/tutorials/platform/web/javascript_bridge.html (read 2026-11-21)
4. https://docs.godotengine.org/en/4.7/tutorials/io/data_paths.html (read 2026-11-21)
5. https://docs.godotengine.org/en/4.7/tutorials/platform/web/customizing_html5_shell.html (read 2026-11-21)
6. `prototypes/netz-web-spike-2026-11-08/SPIKE-NOTE.md` (iPhone, iOS 18.7, Safari tab)
7. `prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md` (iPhone 18 Pro; Godot 4.7.2 source reading)
8. `docs/engine-reference/web/current-best-practices.md` § Fullscreen and pointer lock
