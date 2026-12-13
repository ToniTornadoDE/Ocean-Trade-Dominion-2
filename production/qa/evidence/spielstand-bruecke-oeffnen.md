# Beleg: Brücke öffnen und beanspruchen (Spielstand-Story 025)

Stand: 2026-12-13. **Chromium-Lauf bestanden.**

## Aufbau

- Export des Presets Testbau (Godot 4.7.2, Web, debug). Seit Commit c3f6d4aa liegt `src/spielstand/adapter/idb_bruecke.js` im PCK.
- Der Server ist `tools/versuchsprotokoll-server/server.py` über HTTP auf 127.0.0.1:8942.
- Aufgerufen wird `index.html?szene=bruecke`, das ist die Szene `res://tests/web/bruecke_smoke.tscn`.
- Browser: Chromium, gesteuert über Playwright.

## Ergebnis

| Prüfung | AC | Urteil | Detail |
|---|---|---|---|
| laden | Voraussetzung | BESTANDEN | 5439 Zeichen aus `res://`, mit `JavaScriptBridge.eval` ausgeführt |
| keine_datenbank | AC 1 | BESTANDEN | `open` wirft, und `open` scheitert mit VersionError: beide Male meldet die Brücke `keine_datenbank` |
| oeffnen | AC 1 | BESTANDEN | Stores `journal`, `klein`, `plaetze` |
| beanspruchen | AC 2 | BESTANDEN | 5 Fälle: leere Datenbank, zweimal, mit Marke, Marke schreiben, Marke lesen. Generation +1, Wächter in `journal` und `plaetze` |
| bigint | AC 2 | BESTANDEN | 2^53+1 wird genau erhöht. 2^63−1 und ein beschädigter Eintrag scheitern, ohne zu schreiben |
| durability | AC 3 | BESTANDEN | 8 Lese-Schreib-Transaktionen angefragt, der Browser meldet `durability=strict` |
| Gesamt | | **BESTANDEN** | `BRUECKE_SMOKE: ENDE urteil=BESTANDEN` |

AC 4 („nur Übersetzung“) belegt der Unit-Test `test_skript_enthaelt_nur_uebersetzung`. Er prüft die Codezeilen auf Platzwahl, Migration und Prüfsumme.

In der Konsole stand keine Engine-Fehlerzeile.

Nachweise: `story-025-bruecke-oeffnen/01-chromium.png` und `story-025-bruecke-oeffnen/konsole-chromium.txt`.

## Grenzen

- Das AC fordert kein iPhone. Ob Safari `durability` meldet, ist hier nicht geprüft. Wo die Option fehlt, öffnet die Brücke ohne sie, wie im Spike.
- Die Verhaltensprüfung gegen den Adapter folgt in Story 029 (GDD AC-38).
