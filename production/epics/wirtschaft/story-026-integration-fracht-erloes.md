# Story 026: Integration: Ablieferung durch Fracht, Schiffe und Liniennetz bucht Erlös

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 5; Interactions with Other Systems; AC-43)
**Requirement**: `TR-wirtschaft-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story ersetzt den `FA-Double` durch die echten Systeme Fracht und Nachfrage, Schiffe und Reisen sowie Liniennetz und Takt (Fixture `WP` mit `W1`): Ein Küstenfrachter von Besitzer 1 fährt auf der Linie [1, 2, 3], und an Hafen 1 liegen 120 TEU nach Hafen 3. Wirtschaft bucht den Erlös bei der Ablieferung in die laufende Periode, nicht in die Kasse.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Fracht → Wirtschaft)
**ADR Decision Summary**: Fachsysteme rufen sich innerhalb eines Ereignisses synchron und direkt auf, nur in den Richtungen der Matrix; die Meldung der Ablieferung ist ein Aufruf, kein Ereignis.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine neuen APIs.

**Control Manifest Rules (this layer)**:
- Required: Aufruf nur über `WirtschaftApi`
- Forbidden: Kein Fachsystem nennt eine konkrete Klasse eines anderen
- Guardrail: Aufrufprotokoll-Test prüft die Matrix

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-43** GIVEN Fixture `WP` mit `W1` und den echten Systemen Fracht und Nachfrage, Schiffe und Reisen sowie Liniennetz und Takt, ein K von Besitzer 1 auf L = [1, 2, 3] und 120 TEU an Hafen 1 nach 3, WHEN K an Hafen 3 abliefert, THEN erhält die Periode `erloes` 120 · 17 000 = 2 040 000 mit 120 TEU, und `kasse` bleibt bis zum Stichtag gleich.

---

## Implementation Notes

- Der Test nutzt die Fixture `WP` des Epics `fracht` (Häfen, Distanzen, Linien; nicht den Zeitanker) und die Zeit `T_W` aus Story 007.
- Die Ablieferung löst `ladung_abgeben` aus (`production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`); die Fahrt trägt Schiffe (`production/epics/schiffe/story-020-abfahrt-ereignis-und-reise.md`, `production/epics/schiffe/story-016-ankunft-und-kai-anfrage.md`).
- Wirtschaft ruft nie zurück; die Story prüft, dass E bei der Ablieferung 0 bleibt.

---

## Out of Scope

- Story 009: Buchung mit Doubles
- Epic `engpass`: Kai-Wartezeit und Engpass-Folgen (kosten keine eigene Art, nur entgangene Erlöse)

---

## Files

- `tests/integration/wirtschaft/wirtschaft_fracht_erloes_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_fracht_erloes_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-009-erloes-buchen.md`, `production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`, `production/epics/fracht/story-029-integration-wegplan-mit-liniennetz-und-schiffe.md`, `production/epics/schiffe/story-020-abfahrt-ereignis-und-reise.md`, `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md`
- Unlocks: None
