# Beleg: Startbudget der Regeldaten-Prüfung (Weltdaten Story 011)

- Datum: 2026-12-13
- Zweiter Lauf 2026-12-13 nach Umzug der Messung aus der Suite; die Werte schwanken je nach Last (erster Lauf in der Suite: 11.651 ms und 43.680 ms).
- Rechner: Intel Core i3-1315U (13th Gen), Linux 6.12 (Debian), Godot 4.7.2 headless (`.godot-sdk/`)
- Lauf: `.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . -s tools/ci/weltdaten_startbudget.gd` (Beleg-Skript, Exit 1 bei Überschreitung; nicht Teil der Unit-Suite, weil eine Wanduhr-Messung nicht deterministisch ist)
- Methode: Summe über 100 Läufe von `RegeldatenLader.laden` im selben Aufruf, geteilt durch 100 (Time.get_ticks_usec, nur im Beleg-Skript). Gemessen sind die Stufen, die der Lader heute hat (1 und 2); Stufen 4 bis 6 fehlen noch und sind nicht enthalten.

| Katalog | Mittelwert | Schwelle (vorläufig) |
|---|---|---|
| MVP: 6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen | 8.734 ms | 100 ms |
| 25 Häfen (8 Regionen), 300 Distanzen, 2 Klassen | 71.440 ms | 250 ms |

Das iPhone 18 Pro wurde NICHT gemessen. Auch das Testbuild-Chromium wurde nicht gemessen (nur Headless auf dem Entwicklungsrechner). Die Werte sind Richtwerte. Beide Läufe liegen unter der Schwelle; die Messung ändert den Lader nicht.
