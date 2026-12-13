# Beleg: Startbudget der Regeldaten-Prüfung (Weltdaten Story 011)

- Datum: 2026-12-13
- Rechner: Intel Core i3-1315U (13th Gen), Linux 6.12 (Debian), Godot 4.7.2 headless (`.godot-sdk/`)
- Lauf: `bash tools/ci/run-tests.sh`, Test `tests/unit/weltdaten/weltdaten_lader_budget_test.gd`
- Methode: Summe über 100 Läufe von `RegeldatenLader.laden` im selben Aufruf, geteilt durch 100 (Time.get_ticks_usec, nur im Test). Gemessen sind die Stufen, die der Lader heute hat (1 und 2); Stufen 4 bis 6 fehlen noch und sind nicht enthalten.

| Katalog | Mittelwert | Schwelle (vorläufig) |
|---|---|---|
| MVP: 6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen | 11.651 ms | 100 ms |
| 25 Häfen (8 Regionen), 300 Distanzen, 2 Klassen | 43.680 ms | 250 ms |

Das iPhone 18 Pro wurde NICHT gemessen. Auch das Testbuild-Chromium wurde nicht gemessen (nur Headless auf dem Entwicklungsrechner). Die Werte sind Richtwerte. Beide Läufe liegen unter der Schwelle; die Messung ändert den Lader nicht.
