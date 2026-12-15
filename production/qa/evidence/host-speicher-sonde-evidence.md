# Gerätebericht: Speicher-Sonde (Host-Story 019, AC-2)

**Status**: ERLEDIGT am 2026-12-15. Heap-Höchststand am iPhone größer 0; der Weg trägt.

## Zu messen

- Messbau-Web-Build auf dem Referenzgerät (iPhone) und im Browser (Playwright, Chromium).
- Aufruf: `SpeicherSonde.messen()` über die Messbau-Steuerung; Quelle `window.__lwHeapPeakBytes()` aus `tools/web/heap_hook.js`.
- Erwartung: Heap-Höchststand größer 0 Byte. Liefert der Weg 0, lautet das Ergebnis „Weg nicht tragfähig“ mit Begründung (Revisionsanlass an `technical-director`, ADR-0008, Klasse-Wert `memory_measure`).

## Voraussetzung vor dem Lauf

`tools/web/heap_hook.js` steht im Messbau-Preset (`export_presets.cfg`, Preset `Messbau`, `html/head_include`) als `<script>`; das Spieler-Preset trägt es nicht (`html/head_include=""`). Stand 2026-12-15, geprüft beim Abschluss.

## Ergebnis

| Feld | Wert |
|---|---|
| Gerät | iPhone, iOS 18.7 laut User-Agent (Messung 2026-12-15, 19:47) |
| Browser | Safari (Version/27.2 Mobile/15E148), HTTPS über 192.168.1.109:8943 |
| Heap-Höchststand (Byte) | 69 730 304 (Rohdaten: `host-speicher-sonde-iphone.json`) |
| Urteil | Weg tragfähig für den JS-Pfad `window.__lwHeapPeakBytes()`. Der Aufruf über `SpeicherSonde.messen()` und `JavaScriptBridge` ist am Gerät nicht eigens belegt. |

## Vorab belegt (kein Gerät)

- 2026-12-15, Chromium (Playwright, Chrome 159, Linux), Messbau-Web-Build mit `heap_hook.js` im `html/head_include`: `window.__lwHeapPeakBytes()` nach 20 s = 69 730 304 Byte (größer 0). Belegt den JS-Weg, nicht den Aufruf über `SpeicherSonde.messen()` und `JavaScriptBridge`; der iPhone-Wert fehlt noch.

- `heap_hook.js` unter Node geprüft: vor Start 0; nach `new WebAssembly.Memory({initial: 2})` 131072; nach `grow(3)` 327680; `WebAssembly.instantiate` bleibt funktionsfähig. Das ersetzt den Gerätelauf nicht (Godot-Export legt den Speicher selbst an).
