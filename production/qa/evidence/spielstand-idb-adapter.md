# Beleg: IdbAdapter, GDScript-Übersetzung zur Brücke (Spielstand-Story 027)

Stand: 2026-12-13. **Chromium-Lauf bestanden.**

## Aufbau

- Export des Presets Testbau (Godot 4.7.2, Web) mit `--export-release "Testbau"`. `idb_bruecke.js` liegt im PCK und wird vom Adapter beim ersten `oeffnen` aus `res://` geladen.
- Server: `tools/versuchsprotokoll-server/server.py` über HTTP auf 127.0.0.1:8945, danach gezielt per PID beendet.
- Aufrufe: `index.html?szene=idb_adapter` (Szene `res://tests/web/idb_adapter_smoke.tscn`) und `index.html?szene=bruecke` (Antwortzähler aus dem Review von 026).
- Browser: Chromium, gesteuert über das Playwright-Plugin.

## Ergebnis IdbAdapter (`IDB_ADAPTER_SMOKE`)

| Prüfung | AC | Urteil | Detail |
|---|---|---|---|
| oeffnen | AC 1, V8 | BESTANDEN | asynchron, `fertig(id, &"ok", leer)` |
| beanspruchen | AC 1 | BESTANDEN | Antwortbytes dekodiert: Generation 1 (8 Byte BE) |
| int64 | AC 3 | BESTANDEN | `schreiben` nach plaetze mit Wert und Generation 2^62+1 (`4000000000000001`), `lesen_alle` bytegleich zu `AdapterFormat.antwort_bauen` |
| ergebnisse | AC 1 | BESTANDEN | Generation 0 unter Wächter 1 ergibt `woanders_geoeffnet`, fremder Store `gescheitert`, jeweils ohne Daten |
| wiederoeffnen | V8, §17 | BESTANDEN | `LWBruecke.schliessen()`, zweites `oeffnen` ergibt `ok`, Daten danach lesbar |
| keine_datenbank | V8 | BESTANDEN | werfendes `open`: `gescheitert`; danach scheitert ein Schreiben |
| antworten | Review 026 | BESTANDEN | 10 Aufträge, je genau eine `fertig`-Meldung |
| Gesamt | | **BESTANDEN** | `IDB_ADAPTER_SMOKE: ENDE urteil=BESTANDEN`; 0 Fehler, 0 Warnungen in der Konsole |

## Ergebnis Brücken-Smoke mit Antwortzähler (`BRUECKE_SMOKE`)

Alle 12 Prüfungen sind BESTANDEN, darunter neu `antworten`: 35 Aufträge, genau eine Antwort je Auftrag. Ausgenommen ist der Auftrag der Callback-Prüfung, dessen Antwort an GDScript geht. Das Ergebnis lautet `BRUECKE_SMOKE: ENDE urteil=BESTANDEN`. Es gab keine Fehlerzeile.

## Nachweise

- `story-027-idb-adapter/01-chromium.png`, `story-027-idb-adapter/konsole-chromium.txt` (IdbAdapter)
- `story-027-idb-adapter/02-chromium-bruecke.png`, `story-027-idb-adapter/konsole-chromium-bruecke.txt` (Brücke). Der Screenshot entstand nach 25 s, vor den letzten beiden Prüfungen. Das Endurteil steht in der Konsolendatei bei 31 s.

## Grenzen

- Es gab keinen iPhone-Lauf, das AC verlangt keinen. Die Verhaltensprüfung nach AC-38 folgt in Story 029.
- AC 2 (Callbacks) belegt der Quelltest `test_jeder_callback_liegt_in_einer_mitgliedsvariable_mit_einem_array_parameter`.
