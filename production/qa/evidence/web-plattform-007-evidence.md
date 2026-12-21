# Evidence web-plattform/007: Systemwert der reduzierten Bewegung

**Lauf**: 2026-12-21. Web-Export Preset „Spieler“ (Debug, Stand e06d27e0 plus uncommittete Arbeit anderer Sessions im Arbeitsbaum) in einen Scratchpad-Ordner, eigener statischer Server auf 127.0.0.1 (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, `prefers-reduced-motion: reduce` vor dem Start emuliert. Mitschnitt: Ein Init-Skript umhüllt `otdPlattform.melden` und `rueckrufSetzen` und protokolliert jede Rohmeldung des Skripts samt der Angabe, ob der Rückruf von GDScript schon angemeldet war (Spalte „Rückruf“). Was `WebPlattform` daraus macht, belegen die headless Tests; aus dem Browser ist die Lage in GDScript nicht lesbar.

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| Start mit `reducedMotion: 'reduce'` | Meldung `bewegung` true beim Anmelden | `["bewegung", true, -1]`, Rückruf angemeldet |
| Umschalten auf `'no-preference'` | genau eine Meldung false | 1 Meldung `false` |
| Noch einmal `'no-preference'` | keine Meldung | keine |
| Zurück auf `'reduce'` | genau eine Meldung true | 1 Meldung `true` |

**Adapter:** `reduzierte_bewegung_system` und `lage_geaendert` nur bei Wechsel: `tests/integration/web_plattform/plattform_web_bewegung_test.gd`.

**Gerätelauf iPhone (AC-3, P5):** nicht gemessen; `DisplayServer.accessibility_should_reduce_animation()` nicht verglichen.
