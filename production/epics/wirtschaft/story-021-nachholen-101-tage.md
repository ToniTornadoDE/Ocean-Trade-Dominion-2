# Story 021: Nachholen über 101 Tage: 202 Stichtage je Konto

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Edge Case „Wenn eine Abwesenheit mehrere Stichtage überspannt“; AC-31)
**Requirement**: `TR-wirtschaft-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach 101 Tagen (8 726 400 s) laufen 202 Stichtage je Konto. Ab `uhr_plausibel_s` (100 Tage) fragt der Kern vorher nach; bestätigt der Spieler, laufen alle Stichtage. Die Story prüft am echten Kern, dass genau 202 Stichtage laufen, dass das Hauptbuch die letzten 14 Perioden hält und dass die Prüfsumme der des Live-Laufs entspricht. Die Zeitmessung gehört zu Story 017.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 3, Nachholen und Uhr-Plausibilität)
**ADR Decision Summary**: Nachholen läuft in Zeitscheiben mit gleichem Verhalten in allen Läufen; ab `uhr_plausibel_s` fragt der Kern vor dem Nachholen nach.
**ADR Version**: ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Lauf ist im Headless-Testbau schnell; Zeiten aus ihm sind nur Regressionshinweise, keine Messung.

**Control Manifest Rules (this layer)**:
- Required: Rückfrage der Uhr-Plausibilität vor dem Nachholen
- Forbidden: Ein überspringender Stichtag
- Guardrail: Messungen nur auf dem Zielgerät (Story 017)

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-31** GIVEN den echten Kern, Konto 1 ab +0 und eine bestätigte Uhr-Rückfrage nach 101 Tagen (8 726 400 s), WHEN nachgeholt wird, THEN laufen genau 202 Stichtage, der letzte bei +8 704 800 mit `periode_nr` 41 732, das Hauptbuch hält die Perioden 41 719 bis 41 732, und P ist gleich dem Live-Lauf.
- [ ] GIVEN dieselbe Abwesenheit ohne Bestätigung der Rückfrage, WHEN das Nachholen verlangt wird, THEN läuft kein Stichtag, und der Zustand von Wirtschaft bleibt unverändert (abgeleitet aus dem Edge Case „ab `uhr_plausibel_s` fragt der Kern vorher nach“).

---

## Implementation Notes

- Die Rückfrage gehört dem Kern (Story 020 des Epics `simulationskern`); Wirtschaft ändert dort nichts. Der Test nutzt das Szenario aus Story 020 mit längerer Dauer.
- Der Live-Lauf in Schritten dauert im Test lange; der Test begrenzt ihn mit der Scheibengröße der Fake-Uhr (Story 009 des Kerns).

---

## Out of Scope

- Story 017: Messung der Rechenzeit auf dem Gerät
- Story 020: 30 Stunden

---

## Files

- `tests/integration/wirtschaft/wirtschaft_nachholen_101_tage_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_nachholen_101_tage_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-020-nachholen-und-determinismus.md`, `production/epics/simulationskern/story-020-uhr-plausibilitaet-und-rueckfrage.md`
- Unlocks: None
