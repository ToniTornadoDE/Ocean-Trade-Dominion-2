# Gerätebericht: Speicher-Sonde (Host-Story 019, AC-2)

**Status**: OFFEN. Gerätelauf ausstehend (Geräteblock S18-G). Kein Messwert erhoben.

## Zu messen

- Messbau-Web-Build auf dem Referenzgerät (iPhone) und im Browser (Playwright, Chromium).
- Aufruf: `SpeicherSonde.messen()` über die Messbau-Steuerung; Quelle `window.__lwHeapPeakBytes()` aus `tools/web/heap_hook.js`.
- Erwartung: Heap-Höchststand größer 0 Byte. Liefert der Weg 0, lautet das Ergebnis „Weg nicht tragfähig“ mit Begründung (Revisionsanlass an `technical-director`, ADR-0008, Klasse-Wert `memory_measure`).

## Voraussetzung vor dem Lauf

`tools/web/heap_hook.js` muss im Messbau-Preset (`export_presets.cfg`, `html/head_include`) als `<script>` stehen. Der Eintrag ist nicht Teil dieser Story-Dateien und noch nicht gesetzt (heute `html/head_include=""`).

## Ergebnis

| Feld | Wert |
|---|---|
| Gerät | offen |
| Browser | offen |
| Heap-Höchststand (Byte) | offen |
| Urteil | offen |

## Vorab belegt (kein Gerät)

- 2026-12-15, Chromium (Playwright, Chrome 159, Linux), Messbau-Web-Build mit `heap_hook.js` im `html/head_include`: `window.__lwHeapPeakBytes()` nach 20 s = 69 730 304 Byte (größer 0). Belegt den JS-Weg, nicht den Aufruf über `SpeicherSonde.messen()` und `JavaScriptBridge`; der iPhone-Wert fehlt noch.

- `heap_hook.js` unter Node geprüft: vor Start 0; nach `new WebAssembly.Memory({initial: 2})` 131072; nach `grow(3)` 327680; `WebAssembly.instantiate` bleibt funktionsfähig. Das ersetzt den Gerätelauf nicht (Godot-Export legt den Speicher selbst an).
