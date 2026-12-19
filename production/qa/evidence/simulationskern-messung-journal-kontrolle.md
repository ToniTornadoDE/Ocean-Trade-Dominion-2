# Messprotokoll: Journal-Haltbarkeit und Kontrollverlauf-Bauart (Story simulationskern/045, AC-53, AC-54)

Stand: 2026-12-19. **Status: Headless-Teil durch vorhandene Tests belegt; Messung am Referenzgerät (iPhone 18 Pro, Safari, echter `IdbAdapter`) nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.** Es gibt keine Gerätewerte und keine neue Messung in dieser Story.

## AC-53: Kommando vor dem Schließen des Tabs überlebt

Headless-Teil (Fake-Speicher; zählt laut Story nicht als AC-53, zeigt aber die Kette im Kern), Lauf 2026-12-19:

| Test | Aussage | Ergebnis |
|---|---|---|
| `tests/integration/simulationskern/simulationskern_journal_vor_wirkung_test.gd` (`test_eintrag_liegt_vor_der_annahme_im_speicher`, `test_abgelehntes_aendert_nichts_angenommenes_liegt_beim_ruecksprung_im_speicher`) | Der Journal-Eintrag liegt im Speicher, bevor das Kommando angenommen wird | 11 Fälle, grün |
| `tests/integration/simulationskern/simulationskern_journal_wiedergabe_test.gd` (`test_ac44_gesichertes_kommando_wirkt_nach_neuladen_an_seinem_log_index`) | Ein gesichertes Kommando wirkt nach dem Neuladen an seinem Log-Index | 10 Fälle, grün |

Gerät: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Vergleichswert Spike 3 (nicht in dieser Story gemessen): 10 von 10 mit IndexedDB direkt, nach dem Wegwischen von Safari 3 von 3.

## AC-54: Kosten voller und begrenzter Kontrollverläufe, gewählte Bauart

- Gewählte Bauart: begrenzt mit Deckel 48 Stunden. Datenwert `fenster_max_s` = `"172800"` in `assets/data/regeldaten/kern_klasse_b.json` (Zeile 13).
- Der Code kennt nur die begrenzte Bauart (`src/kern/fenster.gd`, `src/kern/zwischenstand_ablauf.gd`); eine volle Bauart zum Vergleich gibt es nicht. Ein Kostenvergleich voll gegen begrenzt ist headless darum nicht baubar.
- Headless belegt ist das Verhalten der gewählten Bauart: `tests/integration/simulationskern/simulationskern_kontroll_verwaltung_fensterende_test.gd` (3 Fälle, grün) und `tests/integration/simulationskern/simulationskern_kontrollverlauf_test.gd` (6 Fälle, grün), Lauf 2026-12-19.
- Spike-Werte, **nicht in dieser Story gemessen**: Spike 2, voll über 48 Stunden 1 683 ms, begrenzt auf 4 Stunden 142 ms (künstliche Ereignisse).

| Messung | Wert am iPhone 18 Pro | Urteil |
|---|---|---|
| AC-53 Kommando überlebt Schließen des Tabs (Spike-Protokoll) | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
| AC-54 Kosten voll und begrenzt mit echtem Kern | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |

Grenzwerte für die Revisionsklausel von ADR-0001 fehlen weiter (Gate-Check 2026-12-12, Bedenken 4); das Protokoll öffnet die ADR nicht.
