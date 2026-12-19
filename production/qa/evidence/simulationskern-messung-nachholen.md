# Messprotokoll: Nachholen 48 h und Scheibenzeit (Story simulationskern/044)

Stand: 2026-12-19. Status: **Gerätemessung nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.** Der Headless-Teil liegt vor; die Tabelle für das Referenzgerät (iPhone 18 Pro, Safari, Messbau-Preset) bleibt leer, es gibt keine Gerätewerte.

Quelle der Ziele: `design/gdd/simulationskern.md` (Tuning Knobs, AC-51, AC-52). Messregeln: ADR-0008 §7 (Werte unter 10 ms im Safari-Tab sind „nicht gemessen“; Headless-Zeiten sind nur Regressionshinweise) und `production/estimates/pruefpunkt-a-messliste.md` (D5, Zeitbox A 2,5 h). Die Liste nennt für die Revisionsklausel „Messung an Prüfpunkt A“ von ADR-0001 keine festen Grenzwerte (Gate-Check 2026-12-12, Bedenken 4): Dieses Protokoll misst und protokolliert, es öffnet die ADR nicht.

## 1. Headless-Regressionshinweis (kein Abnahmewert)

Test: `tests/integration/simulationskern/simulationskern_messung_nachholen_test.gd`, Aufruf mit `print` der Zeile `MESSUNG nachholen 48h`.

Aufbau: echter Kern mit den produktiven Fachsystemen (`EchterKernAufbau`), Welt gegründet, 1 Linie mit 1 Schiff, Fake-Uhr springt 48 h (172 800 s), Kern rechnet bis Live, Wanduhr mit `Time.get_ticks_usec()` je Bild. Kein Messbau-Schalter (keine Sonde), `testbau` aus, kein Messbau-Preset, Fake-Scheibe mit virtuellem Budget.

| Lauf | Wanduhr gesamt | Bilder (= Rechenscheiben) | Ereignisse | längstes Bild | Nachholtempo |
|---|---|---|---|---|---|
| 1 | 110 012 µs | 4 | 315 | 34 444 µs | 1 570 737-fach |
| 2 | 109 414 µs | 4 | 315 | 32 566 µs | 1 579 322-fach |
| 3 | 110 762 µs | 4 | 315 | 32 632 µs | 1 560 101-fach |

Einordnung:
- Die Rechenzeit liegt unter dem Ziel `nachhol_budget_us` = 2 000 000 µs, das Tempo über 1. Das ist **keine** Aussage zu AC-51: Der Lauf hat nur 315 Ereignisse in 48 h (eine Linie, ein Schiff). Die `SZ`-Dichte von AC-51 (mehrere Linien, Schiffe, Fracht, Wirtschaft, 3 Maßnahmen und 2 Investitionen, 6 Kontrollverläufe) bildet er nicht ab.
- Die 4 Bilder sind keine Scheiben im Sinn von `scheiben_budget_us`: Die Fake-Scheibe zählt virtuelle Zeit, der Kern teilt nach ihr. Die Bildzeiten (bis 34 ms) sagen deshalb nichts über `scheiben_budget_us` + `c_max_us`.
- Maschine, Last und Engine-Build der Headless-Läufe: Godot 4.7.2 headless, Linux-Entwicklungsrechner, nicht als Referenz erfasst.

## 2. Messung am Referenzgerät (offen)

Vorbedingung: Messbau-Preset (Feature-Tag `messbau`, `testbau` aus), Host-Epic liefert die Sonden-Steuerung (`MessbauSteuerung`, Story-Abgrenzung: nicht Teil dieser Story). Der Messweg für das Nachholen am Gerät, mit den Systemen von Prüfpunkt A und der Dichte aus D5 der Messliste, fehlt noch im Host.

| Messung | Ziel | Wert am iPhone | Urteil |
|---|---|---|---|
| AC-51 Rechenzeit 48 h, `SZ`-Dichte | unter `nachhol_budget_us` (2 000 000 µs) | offen | offen |
| AC-51 Nachholtempo | über 1 | offen | offen |
| AC-52 erste Prognose-Anzeige | unter `prognose_erstanzeige_us` (100 000 µs) | offen | offen |
| AC-52 längste Scheibe | höchstens `scheiben_budget_us` + `c_max_us` | offen | offen |
| AC-52 Scheiben darüber | 0 | offen | offen |

Regeln für die Eintragung: Werte unter 10 ms einzelner Scheiben als „nicht gemessen“ eintragen, Aggregat (Anzahl, Summe, Maximum, Median nach Warmlauf) über viele Scheiben berichten. Messfehler durch die Sonde nennen (ADR-0008, Performance Implications). Vergleichswerte Spike 2: 414 ms Nachholen, erste Anzeige 7 ms, längste Scheibe 9 ms, 0 von 149 Scheiben darüber (künstliche Ereignisse).
