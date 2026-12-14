# Story 041: Geänderte Regeldaten beim Laden

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11 und 17; Edge Cases „beim Laden andere Regeldaten als beim Sichern“)
**Requirement**: `TR-kern-011`, `TR-kern-003`, `TR-kern-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liegen beim Laden andere Regeldaten (Klasse A) vor als beim Sichern, gelten die neuen ab der gespeicherten Spielzeit für die ganze Abwesenheit. Zwischenstände und offene Kontrollverläufe werden verworfen, die betroffenen Eingriffe lauten „nicht ermittelt (Regeländerung)“, und bei geänderten Phasen erhält die Warteschlange neue Schlüssel. Journal-Kommandos, deren Log-Indizes sich durch neu berechnete KI-Kommandos ändern, wirken zu ihrem Zeitstempel als Letztes der Sekunde.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (§9); ADR-0001 Entscheidung 3 (`kontrolle_nicht_ermittelt` mit Grund `regeldaten_geaendert`)
**ADR Decision Summary**: Ein Deploy mit neuer `regeldaten_version` verwirft beim nächsten Laden Zwischenstände und offene Kontrollverläufe; der Kern ruft `kontrolle_nicht_ermittelt(..., &"regeldaten_geaendert")` nach `zuruecksetzen`.
**ADR Version**: 2026-11-23 (ADR-0004), 2026-12-11 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. **Befund K1:** Journal-Einträge aus `R1` tragen die Kommandoart als Namen; ändert `R2` die Zahlen-IDs der Arten, bleibt der Eintrag lesbar, weil der Name gilt.

**Control Manifest Rules (this layer)**:
- Required: Ein Deploy mit neuer `regeldaten_version` verwirft Zwischenstände und offene Kontrollverläufe
- Required: Journal und Log kodieren die Kommandoart als Namen (Text)
- Forbidden: Zwischenstand-Neuanlage bei geänderten Regeldaten

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-47** GIVEN ein Stand aus `R1` mit Zwischenstand und offenem Kontrollauftrag, geladen mit `R2` (geänderte Phase), WHEN nachgeholt wird, THEN gilt `R2` ab der gespeicherten Spielzeit, die Warteschlange trägt neue Schlüssel, Zwischenstand und Auftrag sind verworfen, und die Eingriffe lauten „nicht ermittelt (Regeländerung)“.
- [ ] **AC-69** GIVEN ein Journal-Eintrag aus `R1` und KI-Kommandos, die unter `R2` andere Log-Indizes ergeben, WHEN geladen wird, THEN wirkt das Kommando zu seinem Zeitstempel als Letztes seiner Sekunde; ist es nun ungültig, wird es verworfen, E bleibt unverändert, und sein Eingriff lautet „nicht ermittelt (Regeländerung)“.

---

## Implementation Notes

- Fixtures `R1`, `R2` stammen aus Story 012.
- Jeder Teilfall hat eine Gegenprobe ohne Regeländerung.

---

## Out of Scope

- Story 032: Laden, das ganz scheitert
- Story 038: Neuanlage des Zwischenstands bei unveränderten Regeldaten

---

## Files

- `src/kern/kern.gd` (Ladeweg: `kontrolle_nicht_ermittelt(..., &"regeldaten_geaendert")` nach `zuruecksetzen`; nachgetragen bei der Planung von Sprint 13, 2026-12-14)
- `src/kern/regel_wechsel.gd`
- `tests/integration/simulationskern/simulationskern_regeldaten_aenderung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_regeldaten_aenderung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-032-laden-scheitert-ganz.md`, `story-036-zwischenstaende-und-versuche.md`, `story-038-hauptwert-sichern-und-marke.md`
- Unlocks: None
