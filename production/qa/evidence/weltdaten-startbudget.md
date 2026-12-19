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

## Lauf mit Stufen 1 bis 6 (2026-12-19)

- Rechner: x86_64, Intel(R) Core(TM) i3-1315U (13th Gen), Linux 6.12 (Debian)
- Bau: Godot 4.7.2 headless, Debug (`.godot-sdk/`, kein Export)
- Lauf: `.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . -s tools/ci/weltdaten_startbudget.gd`, Exit 0
- Läufe: je Messung 100 im selben Aufruf, Mittel = Summe / 100, davor ein Aufwärmlauf (nicht gezählt)
- Ladeweg wie im Host (`Host.starten`): `RegeldatenLader.laden` mit `vorgaben.json` und `stellschrauben.json` aus `assets/data/` (Stufen 1 bis 5), danach `Darstellung.aus_text` (Stufe 6). `assets/data/darstellung/hausfarben.json` existiert nicht, der Hausfarben-Leser lief also mit leerem Text (Fehlpfad `darstellung_fehlt`, wie im Host heute). Der Lauf prüft, dass der Lader gültig ist, `brennpunkte_regeln` gesetzt ist und das Protokoll leer bleibt.
- Darstellungsdaten der Fabrik-Kataloge: vom Skript erzeugt, Lage je Hafen, ein Bogen je Distanzpaar.

| Katalog | Stufen 1 bis 3 | Stufen 4 und 5 | Stufe 6 | Summe | Schwelle (vorläufig) |
|---|---|---|---|---|---|
| MVP: 6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen | 7.052 ms | 0.061 ms | 2.207 ms | 9.321 ms | 100 ms |
| 25 Häfen (8 Regionen), 300 Distanzen, 2 Klassen | 27.749 ms | -0.566 ms | 9.808 ms | 36.991 ms | 250 ms |
| Echte Dateien aus `assets/data/` (nicht Teil der Schranke) | 10.353 ms | 0.023 ms | 2.664 ms | 13.039 ms | – |

- Stufen 1 bis 3: Lader ohne Vorgaben und Stellschrauben. Stufen 4 und 5: Mittel des vollen Laders minus Mittel ohne Klasse B; der Wert liegt im Rauschen (der negative Wert zeigt das), die Stufen sind gegenüber 1 bis 3 vernachlässigbar. Summe = voller Lader + Stufe 6.
- Beide Summen liegen unter der Schwelle. Die Werte schwanken je nach Last des Rechners (frühere Läufe nur Stufen 1 und 2: MVP 8.734 ms, 25 Häfen 71.440 ms).
- Das iPhone 18 Pro wurde NICHT gemessen. Das Testbuild-Chromium wurde NICHT gemessen. Die Werte sind Desktop-Richtwerte, kein Gerätebeleg (ADR-0008 §7).
