# Story 002: Fixture `M` (welt_mini) als konstante Daten

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Der Lader bekommt die Dateiinhalte als Text, `FileAccess` ruft nur der Host. So bleibt der Lader ohne Dateisystem mit konstanten Fixtures testbar.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Fixtures sind GDScript-Konstanten; kein `FileAccess`, kein Import.

**Control Manifest Rules (this layer)**:
- Required: Testdaten liegen in `tests/fixtures/weltdaten/` als Konstanten oder Fabrikfunktionen; Zahlen stehen auch in Fixtures als Strings.
- Forbidden: geteilter veränderlicher Zustand zwischen Tests; Dateizugriff in Unit-Tests.
- Guardrail: Jeder Test baut seine Fixture neu (Fabrikfunktion liefert tiefe Kopie).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md`, Abschnitt Acceptance Criteria (Fixtures):*

- [ ] `welt_mini.gd` liefert `M` als Roh-Text-Fabrik: 2 Regionen (Häfen 1 und 2 in Region 1, Häfen 3 und 4 in Region 2), 4 Häfen, 6 Distanzzeilen mit den Werten 60, 80 und 100, 2 Schiffsklassen mit Platzhaltern für Geld.
- [ ] Eine Variante liefert dieselben Einträge in verwürfelter Reihenfolge; beide Varianten haben nach Normalisierung gleichen Inhalt.
- [ ] Zwei Aufrufe der Fabrik liefern unabhängige Kopien: Ändern der ersten ändert die zweite nicht.

---

## Implementation Notes

*Aus dem GDD-Abschnitt Acceptance Criteria und ADR-0004 Abschnitt 1:*

Die Fixture trägt die Regeldaten-Datei als JSON-Text im Aufbau von `regeldaten.json`, Abschnitt `welt`, mit allen Zahlen als Strings. Die Geometrie-Fixtures `K`, `D` und `U` gehören zu den Bauwerkzeug-Stories 016 bis 019 und werden dort angelegt. Der Helfer `mit_abdruck(roh)` entsteht in Story 003.

---

## Out of Scope

- Story 003: `mit_abdruck(roh)`.
- Story 014 bis 019: Geometrie-Fixtures `K`, `D`, `U`.

---

## Files

- `tests/fixtures/weltdaten/welt_mini.gd`
- `tests/unit/weltdaten/weltdaten_fixture_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: smoke check pass (`production/qa/smoke-*.md`); die Fixture-Selbsttests laufen im Unit-Lauf mit.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/weltdaten/story-007-welt-leser.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`, `production/epics/weltdaten/story-012-darstellung-leser-fehlerpfad.md`
