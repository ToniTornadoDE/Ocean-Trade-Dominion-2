# Story 021: Messung an Prüfpunkt A

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Formel `lauf_rechenzeit`; AC-47; Open Questions 5 und 14)
**Requirement**: `TR-prognose-008`, `TR-prognose-006` (Speicher der Zustandskopien)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Eine eigene Messung auf dem Referenzgerät, kein CI-Gate. Sie klärt, ob die erste Stufe unter `prognose_erstanzeige_us` (100 ms) erscheint, ob ein Lauf in höchstens 15,5 s fertig ist, ob Abschlüsse vor der ersten Stufe des sichtbaren Laufs fertig werden und wie groß die bis zu 10 Zustandskopien sind. Die Ergebnisse speisen die Revisionsklausel „Messung an Prüfpunkt A“ von ADR-0001, ADR-0003 und ADR-0006.

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (Scheibenbudget, Wanduhr im Host); ADR-0008: Test- und Messinfrastruktur (Sonden); ADR-0006: Prognose- und Nachweis-Pipeline (Performance Implications)
**ADR Decision Summary**: Budgets sind Wanduhr-Mikrosekunden des Hauptthreads, gemessen vom Host; Messungen laufen über Sonden im Web-Build und werden protokolliert. Prognose-Lauf 3,2 s (Spike) bzw. 15,5 s (Platzhalter), wartet auf Messung A.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-07 (ADR-0008); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export Single-Thread; Messung auf dem Referenzgerät wie im Simulationskern. Browser-Prüfungen mit dem Plugin `playwright@claude-plugins-official` (Nutzervorgabe).

**Control Manifest Rules (Feature)**:
- Guardrail: Prognose-Lauf 3,2 s (Spike) bzw. 15,5 s (Platzhalter); 10 Zustandskopien auf höchstens 4 Lauf-Forks und 6 Abschluss-Forks.

---

## Acceptance Criteria

- [ ] **AC-1 Sichtbarer Lauf (GDD AC-47, erster Durchgang).** Im Web-Build auf dem Referenzgerät mit `PG-1` und 3 Kandidaten wird das Sheet 20-mal ohne laufende Abschlüsse geöffnet. Protokolliert werden der Median bis zur ersten Stufe (Ziel unter 100 ms), der früheste Zeitpunkt von „wird gerechnet“ (frühestens 150 ms), die Zeit bis Fertig (Ziel höchstens 15,5 s) und verlorene Frame-Takte der Live-Simulation über `frame_us` (Ziel 0).
- [ ] **AC-2 Mit Abschlüssen (GDD AC-47, zweiter und dritter Durchgang).** Mit 3 laufenden Abschlüssen (zusammen 10 Forks) wird protokolliert, ob jeder Abschluss vor der ersten Stufe des sichtbaren Laufs am Horizont ist und wie lange je Abschluss (Ziel höchstens 7,7 s). In einem dritten Durchgang wird 20-mal eine Maßnahme mit eigenem Nachweis bestätigt und die App nach 2 s geschlossen; protokolliert wird der Anteil „Abgelegt unvollständig“.
- [ ] **AC-3 Speicher (Prognose OQ-14).** Die Größe einer Zustandskopie und der Speicher bei 10 gleichzeitigen Kopien werden auf dem Referenzgerät beziffert und protokolliert.

---

## Implementation Notes

- Wanduhrzeiten erscheinen in keinem Unit-Test; die Werte stehen nur im Evidenzdokument.
- Werden Ziele verfehlt, ist das ein Befund für die Revisionsklausel der ADRs, kein Fehlschlag der Story; die Story schließt mit protokollierten Werten.

---

## Out of Scope

- Story 012: Rechenzeit-Formel (GDD AC-46)
- Kalibrierung der Schwellen (Prognose OQ-6, `systems-designer`)

---

## Files

- `production/qa/evidence/prognose-pruefpunkt-a-evidence.md` (neu)
- Messsonde im Web-Testbau (Ort nach ADR-0008, in `/dev-story` festlegen)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierte Messung in `production/qa/evidence/prognose-pruefpunkt-a-evidence.md` (statt Integrationstest; eigene Messung, kein CI-Gate)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-012-budget-im-planer.md`, `production/epics/prognose/story-014-abschluesse-begrenzen-verwerfen.md`, `production/epics/prognose/story-019-determinismus-keine-wirkung.md`
- Wartet auf (ohne Story, nicht blockierend): Referenzgerät für Prüfpunkt A (`performance-analyst`)
- Unlocks: None
