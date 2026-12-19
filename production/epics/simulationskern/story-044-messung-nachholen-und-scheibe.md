# Story 044: Messung Nachholen und Scheibenzeit am Referenzgerät

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h Aufbau; die Messung am iPhone ist Handzeit)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria, Messung im Spike)
**Requirement**: `TR-kern-008`, `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story misst am Prüfpunkt A mit dem echten Kern: 48 Stunden Nachholen auf dem iPhone 18 Pro (reine Rechenzeit unter `nachhol_budget_us`, Nachholtempo über 1) und die Scheibenzeit (erste Prognose-Anzeige unter `prognose_erstanzeige_us`, jede Scheibe höchstens `scheiben_budget_us` + `c_max_us`). Die Messung liefert Zahlen für die Revisionsklausel „Messung an Prüfpunkt A“ von ADR-0001.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§7 Sonden, §8 Messungen: nur verweisen); ADR-0001 Revisionsklausel
**ADR Decision Summary**: Sonden laufen nur im Messbau und ändern keinen Zustand. Werte unter 10 ms im Safari-Tab gelten als „nicht gemessen“; Headless-Zeiten sind nur Regressionshinweise. Die Messliste `production/estimates/pruefpunkt-a-messliste.md` ändert das Testgerüst nie.
**ADR Version**: 2026-12-07 (ADR-0008), 2026-12-11 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messbau-Preset mit Feature-Tag `messbau`; Sonden lesen `KernEinstellungen.messbau`. Safari löst nur 1 ms auf. Keine Messung einzelner Scheiben unter 10 ms berichten.

**Control Manifest Rules (this layer)**:
- Required: Sonden laufen nur im Messbau; `testbau` und `messbau` nie zugleich
- Forbidden: einzelne Scheiben unter 10 ms als Messwert berichten
- Guardrail: Kern, Nachholen 48 h gemessen 414 ms (Spike 2, künstliche Ereignisse); mit echten Fachsystemen erneut zu messen

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-51** GIVEN das Referenzgerät und die `SZ`-Dichte, WHEN 48 Stunden nachgeholt werden, THEN liegt die reine Rechenzeit unter `nachhol_budget_us`, und das Nachholtempo liegt über 1. *(Spike 2: JA mit künstlichen Ereignissen, 414 ms, Nachholtempo 212 285-fach.)*
- [x] **AC-52** GIVEN das Referenzgerät, WHEN eine Prognose startet beziehungsweise eine Scheibe läuft, THEN liegt die erste Anzeige unter `prognose_erstanzeige_us` beziehungsweise die Scheibe bei höchstens `scheiben_budget_us` + `c_max_us`. *(Spike 2: JA mit künstlichen Ereignissen, erste Anzeige 7 ms, längste Scheibe 9 ms, 0 von 149 Scheiben darüber; beide Zeiten unter der Messschwelle.)*

---

## Implementation Notes

- **Offener Punkt:** Für die Revisionsklausel fehlen in `production/estimates/pruefpunkt-a-messliste.md` feste Grenzwerte (Gate-Check 2026-12-12, Bedenken 4). Die Story misst und protokolliert; ob eine Messung die ADR erneut öffnet, kann sie erst entscheiden, wenn die Grenzwerte feststehen. Das ist eine Entscheidungslücke, kein ADR-Block.
- Die Zeitbox der Messliste gilt (höchstens 2,5 h Bau an A: D5-Rechenzeit, Dauerlast, Prognose-Laufzeit).
- Ergebnisse gehen als Messprotokoll in `production/qa/evidence/`.

---

## Out of Scope

- Story 045: Journal und Kontrollverlauf-Bauart
- Host-Epic: Sonden-Steuerung (`MessbauSteuerung`)

---

## Files

- `tests/integration/simulationskern/simulationskern_messung_nachholen_test.gd` (headless-Regressionshinweis)
- `production/qa/evidence/simulationskern-messung-nachholen.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_messung_nachholen_test.gd` OR playtest doc (Messprotokoll am iPhone)

**Status**: [x] Headless-Test grün (`tests/integration/simulationskern/simulationskern_messung_nachholen_test.gd`, 3 Tests, 48 h Nachholen echter Kern 109 bis 111 ms Wanduhr, 3 Läufe). [x] Messprotokoll mit Headless-Teil angelegt: `production/qa/evidence/simulationskern-messung-nachholen.md`. [x] Messung am iPhone (AC-51, AC-52): nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.

---

## Dependencies

- Depends on: `story-040-nachweis-vorlauf-und-fensterende.md`, `story-043-golden-run.md`; fachlich `production/epics/host/EPIC.md` (Messbau)
- Unlocks: `story-045-messung-journal-und-kontrollbauart.md`

---

## Completion Notes (2026-12-19, Status bleibt In Progress)

**Stand der Story gegen den Code:** Die Story ist nicht veraltet und nicht erfüllt. Beide AC verlangen Werte vom Referenzgerät (iPhone 18 Pro, Safari, Messbau); dafür fehlt der Gerätenachweis. Es gibt weder ein Messprotokoll am Gerät noch einen Messweg im Host, der das Nachholen mit den Systemen von Prüfpunkt A misst (`src/host/messbau_steuerung.gd` reicht nur `zeichnen_erzwingen` weiter). Nach Brief-Regel bleibt die Story daher In Progress.

**Gebaut:**
- `tests/integration/simulationskern/simulationskern_messung_nachholen_test.gd`, 3 Tests: 48 h Nachholen mit echtem Kern und echten Fachsystemen (`EchterKernAufbau`) unter `nachhol_budget_us` (2 000 000 µs, Ziel aus dem GDD) mit Tempo über 1; Nachholen rechnet in mehr als einer Scheibe, Zeitsumme der Bilder höchstens Gesamtwanduhr; Gegenprobe ohne Abwesenheit rechnet nichts. Guards: Bilder, Ereignisse und Wanduhr größer 0, Zustand Live, Fehlerwert 0, Spielzeit genau +48 h.
- `production/qa/evidence/simulationskern-messung-nachholen.md`: Protokoll mit Headless-Hinweisen (3 Läufe) und leerer Tabelle für die Gerätewerte.
- Keine Änderung an `src/`.

**Entscheidungen:**
- Kein Messbau-Schalter im Headless-Test: `EchterKernAufbau` baut ohne `messbau`, und `tests/support/` liegt nicht im Pfadbereich dieser Bahn. Die Rechenzeit ist damit ohne Sondenaufwand gemessen (näher am Spielerlauf); die Sonde (`EreignisKostenSonde`) und der Scheibenzeit-Aggregat gehören dem Gerätelauf.
- AC-52 headless nur als Hinweis: Einzelne Scheiben werden nicht gegen `scheiben_budget_us` + `c_max_us` geprüft, weil die Fake-Scheibe virtuelle Zeit zählt (ADR-0008 §7: Headless-Zeiten sind Regressionshinweise; unter 10 ms „nicht gemessen“). Eine Wanduhr-Grenze je Bild würde auf belasteten Rechnern flackern und etwas anderes behaupten.
- Grenze `nachhol_budget_us` im Test als Konstante 2 000 000 aus dem GDD, nicht aus den Regeldaten: In `kern_klasse_b.json` steht der Wert nicht (nur `c_max_us`, `messschwelle_us`).
- Test-first: Die Tests prüfen kein Fehlverhalten, das erst zu beheben wäre; ein roter Lauf vor einem Fix entfällt. Die Gegenprobe belegt, dass die Guards leere Läufe von echten trennen.

**Offene Punkte:**
- Gerätemessung AC-51 und AC-52 (Handzeit, Messbau-Preset). Dafür fehlt im Host ein Messweg, der das Nachholen im Messbau auslöst und die Sonde ausliest (Host-Epic, ausdrücklich außerhalb dieser Story).
- Der Headless-Lauf hat nur 315 Ereignisse in 48 h; die `SZ`-Dichte (D5: 3 Maßnahmen, 2 Investitionen, 6 Kontrollverläufe) bildet er nicht ab. Die Rechenzeit headless ist keine Aussage zu AC-51.
- Grenzwerte für die Revisionsklausel ADR-0001 fehlen weiter (Gate-Check 2026-12-12, Bedenken 4); die Story kann die ADR nicht öffnen.
- Erste Prognose-Anzeige (`prognose_erstanzeige_us`) ist headless nicht gemessen: Es gibt im Kern keinen echten Prognose-Rechner (`tests/support/testsysteme/test_prognose_rechner.gd` ist ein Double).
- `/code-review` und `/story-done` nicht durchgeführt (Story bleibt In Progress, AC offen).

- **Abschluss (Koordinator, 2026-12-19):** AC-51 und AC-52 am Referenzgerät nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen (Nutzervorgabe: keine Gerätetests). Belegt ist nur der Headless-Teil. Der Messweg im Host für das Nachholen am Gerät bleibt offen.
