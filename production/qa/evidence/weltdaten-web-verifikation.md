# Beleg: Verifikation der Datenschicht im Web-Export (Weltdaten-Story 005)

Stand: 2026-12-13. **Chromium-Lauf bestanden.**

## Aufbau

- Export des Presets Testbau (Feature-Tag `testbau`, Godot 4.7.2, Web, `thread_support=false`, Compatibility) mit `--export-release "Testbau"`. Das Preset blieb unverändert.
- Server: `tools/versuchsprotokoll-server/server.py` über HTTP auf 127.0.0.1:8946, danach gezielt per PID beendet.
- Aufruf: `index.html?szene=weltdaten` (Szene `res://tests/web/weltdaten_verifikation.tscn`, Weiche in `tests/web/testgeruest_web.gd`).
- Browser: Chromium (WebGL 2.0), gesteuert über das Playwright-Plugin.
- Die Szene nutzt `messen()`, denselben Codepfad wie der Integrationstest `tests/integration/weltdaten/weltdaten_web_verifikation_test.gd` headless.

## Ergebnis (`WELTDATEN_WEB`)

| Prüfung | AC | Browserwert | Vergleichswert | Urteil |
|---|---|---|---|---|
| Abdruck der festen Eingabe aus Story 004 | AC 1 | `add818d2dc6ebd1c2748ab388277481550604b01ba360fbbebb597f8deafeb1b` | headless-Referenz `AbdruckReferenz.ABDRUCK`: `add818d2dc6ebd1c2748ab388277481550604b01ba360fbbebb597f8deafeb1b` | GLEICH |
| Größe `res://assets/data/spielstand/spielstand_werte.json` im Paket | AC 2 | 726 Byte | Quelle `stat -c%s`: 726 Byte | GLEICH |
| SHA-256 derselben Datei im Paket | AC 2 | `69640876c53d1d322871d8e22621d13415cb84b9cc42daee5d5d23b6a638fdfb` | Quelle `sha256sum`: `69640876c53d1d322871d8e22621d13415cb84b9cc42daee5d5d23b6a638fdfb` | GLEICH |
| `.import`-Datei neben der JSON im Paket | AC 2 | `import_datei=false` | Quelle: keine `.import`-Datei | keine Umwandlung |
| Gesamt | AC 3 | `WELTDATEN_WEB: ENDE urteil=BESTANDEN` | | **BESTANDEN** |

Die Quellwerte wurden um 2026-12-13T21:36:30+01:00 gemessen, unmittelbar nach dem Export und vor dem Browserlauf. Die Konsole zeigte 0 Fehler und 0 Warnungen.

## Exportfilter für `*.json`

Das Preset Testbau exportiert mit `export_filter="all_resources"`. Godot erkennt `.json` als Ressource ohne Importer, deshalb liegt die Datei ohne `.import`-Umwandlung im PCK. Schon ein Probe-Export vor der Story zeigte das: der Pfad steht im PCK, eine `spielstand_werte.json.import` nicht. Ein eigener Filter für `*.json` ist darum nicht nötig, und das Preset des Host-Epics blieb unberührt. `tools/*` ist im Preset ausgeschlossen.

## Nachweise

- `story-005-verifikation-web-export/01-chromium.png`: Screenshot der Prüfszene mit allen vier Zeilen.
- `story-005-verifikation-web-export/konsole-chromium.txt`: Konsolenprotokoll mit beiden Vergleichswerten.
- `story-005-verifikation-web-export/stamp.txt`: Inhalts-Hashes der geprüften Dateien.

## Grenzen

- Es gab keinen Lauf auf einem echten Gerät (iPhone, Safari). Das ist laut Story Out of Scope.
- Die Beispieldatei gehört dem Spielstand-Epic. Ändert sie sich, ändern sich Größe und Hash; der Vergleich gilt je Lauf zwischen Quelle und Paket.
