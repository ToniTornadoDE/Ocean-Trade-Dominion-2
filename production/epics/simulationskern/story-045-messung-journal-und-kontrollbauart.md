# Story 045: Messung Journal-Haltbarkeit und Kontrollverlauf-Bauart

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h Aufbau; die Messung am iPhone ist Handzeit)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria, Messung im Spike)
**Requirement**: `TR-kern-003`, `TR-kern-006`, `TR-kern-011`, `TR-kern-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die letzte Messstory an Prüfpunkt A: (1) Nach einem Spielerkommando direkt vor dem Schließen des Tabs enthält der Speicher beim nächsten Start das Kommando (Spike 3: 10 von 10); (2) die Kosten voller und begrenzter Kontrollverläufe am Referenzgerät mit dem echten Kern, mit der gewählten Bauart und dem Deckel 48 Stunden.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3, Performance Implications); ADR-0002 (Journal)
**ADR Decision Summary**: Das Ergebnis eines Eingriffs kommt aus Kontrollverläufen; gewählt ist die begrenzte Bauart mit `fenster_max_s` 172 800. Die gültige Kostenzahl liefert Prüfpunkt A (sechs Verläufe hochgerechnet rund 2 525 ms je 48 h, Annahme D5, nicht gemessen).
**ADR Version**: 2026-12-11 (ADR-0001), 2026-12-12 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Test am iPhone braucht den echten `IdbAdapter` aus dem Spielstand-Epic und das Preset `testbau` oder `messbau`. Safari löst nur 1 ms auf.

**Control Manifest Rules (this layer)**:
- Required: Messungen nur über die Messliste (`production/estimates/pruefpunkt-a-messliste.md`); sie wird durch das Testgerüst nie geändert
- Forbidden: einzelne Scheiben unter 10 ms als Messwert berichten
- Guardrail: Kontrollverläufe rund 420 ms (Spike), 2 s (Platzhalter), 1 683 ms (gemessen mit künstlichen Ereignissen)

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-53** GIVEN das Referenzgerät, WHEN der Tab direkt nach einem Spielerkommando geschlossen wird, THEN enthält der Speicher beim nächsten Start das Kommando in allen Versuchen des Spike-Protokolls. *(Spike 3: JA mit IndexedDB direkt, 10 von 10; nach dem Wegwischen von Safari 3 von 3.)*
- [ ] **AC-54** GIVEN das Referenzgerät, volle und begrenzte Kontrollverläufe, WHEN beide gemessen sind, THEN dokumentiert der Spike die Kosten je Bauart und benennt die gewählte. *(Spike 2: voll über 48 Stunden 1 683 ms, begrenzt auf 4 Stunden 142 ms, gewählt ist begrenzt mit Deckel 48 Stunden.)*

---

## Implementation Notes

- **Offener Punkt:** Wie bei Story 044 fehlen feste Grenzwerte für die Revisionsklausel; die Story misst und protokolliert.
- **Abhängigkeit:** AC-53 braucht den echten Spielstand-Adapter und damit das Spielstand-Epic. Ohne ihn lässt sich nur der Fake-Teil prüfen (zählt nicht als AC-53).
- Mit Kausal-Tags wurde nicht gemessen; sie entfallen seit 2026-11-23.

---

## Out of Scope

- Story 044: Nachholen und Scheibenzeit
- Spielstand-Epic: Haltbarkeit des Platzes

---

## Files

- `tests/integration/simulationskern/simulationskern_messung_journal_test.gd`
- `production/qa/evidence/simulationskern-messung-journal-kontrolle.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_messung_journal_test.gd` OR playtest doc (Messprotokoll am iPhone)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-030-laden-und-journal-wiedergabe.md`, `story-036-zwischenstaende-und-versuche.md`, `story-044-messung-nachholen-und-scheibe.md`; fachlich `production/epics/spielstand/EPIC.md` (echter Adapter)
- Unlocks: None
