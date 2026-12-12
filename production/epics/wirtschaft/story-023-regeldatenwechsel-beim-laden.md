# Story 023: Neue Regeldaten-Version beim Laden

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Edge Cases „Kreditrahmen unter die Schuld“ und „neue Regeldaten-Version“; AC-33)
**Requirement**: `TR-wirtschaft-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story belegt, dass ein Spielstand mit einer neuen Regeldaten-Version geladen wird, ohne dass Wirtschaft rückwirkend rechnet: Der Kreditrahmen folgt sofort dem neuen `kaufpreis`, die laufende Periode wird am Stichtag mit den dann geltenden Werten gerechnet, gebuchte Käufe bleiben stehen, und es gibt keine Zwangstilgung.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8 Laden); ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Beim Laden wird nichts neu gerechnet; Regeldaten werden mit dem Spielstand gegen ihre Version geprüft, und Werte gelten ab dem Laden.
**ADR Version**: ADR-0002 2026-12-12 · ADR-0004 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine neuen APIs.

**Control Manifest Rules (this layer)**:
- Required: Kein Neuberechnen von Zustand beim Laden
- Forbidden: Zwangstilgung, Konkurs
- Guardrail: Regeldaten ändern keine gebuchten Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-33** GIVEN einen Spielstand bei +10 800 mit 1 K, `schuld` 3 600 000 und einer gebuchten `kauf`-Zeile von 7 200 000, geladen mit einer neuen Regeldaten-Version, in der K `kaufpreis` 6 000 000 und `betriebskosten_tag` 864 000 hat, WHEN `kredit_aufnehmen(1)` kommt und der Stichtag +21 600 ohne Erlöse läuft, THEN ist der Rahmen sofort 3 000 000, und die Antwort ist `rahmen_ueberschritten`; `betrieb` ist rund_div(21 600 · 864 000, 86 400) = 216 000 für die ganze Periode; die `kauf`-Zeile bleibt 7 200 000; es gibt keine Zwangstilgung, und `schuld` bleibt 3 600 000.

---

## Implementation Notes

- Die Behandlung geänderter Regeldaten beim Laden ist Sache des Kerns (Story 041 des Epics `simulationskern`); Wirtschaft liest die Werte zum Stichtag frisch aus Regeldaten und Weltdaten, speichert sie nicht im Abschnitt.
- Der Test lädt über den Fake-Speicher und die zwei Regeldaten-Fixtures; die Weltdaten-Fixture entsteht in Story 007.
- Zinsen und automatische Tilgung laufen mit dem Rahmen unterhalb der Schuld normal weiter.

---

## Out of Scope

- Epic `weltdaten`, Story 024: Regeldatenwechsel im Lader
- Story 019: Abschnitt

---

## Files

- `tests/integration/wirtschaft/wirtschaft_regeldatenwechsel_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_regeldatenwechsel_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-019-abschnitt-schreiben-und-lesen.md`, `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md`, `production/epics/weltdaten/story-024-integration-regeldatenwechsel.md`
- Unlocks: None
