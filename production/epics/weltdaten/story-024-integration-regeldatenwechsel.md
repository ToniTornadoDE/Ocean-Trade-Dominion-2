# Story 024: Integration, Regeldaten-Wechsel im Standardszenario

> **Epic**: Weltdaten
> **Status**: Blocked — BLOCKED: braucht das Standardszenario `SZ` des Simulationskerns, Nachholen und Kern-Laden; deren Stories sind noch nicht angelegt und gebaut
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-001`, `TR-weltdaten-003`, `TR-weltdaten-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Darstellungsdaten gehen nicht in Prüfsumme, Zwischenstände und Regeldaten-Version ein. Eine neue Regeldaten-Version liefert ab dem Laden nur die neuen Werte; Ergänzungen lassen bestehende Kennungen gültig.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Läuft headless mit Fake-Uhr und Seed aus dem Standardszenario.

**Control Manifest Rules (this layer)**:
- Required: Ein Deploy mit neuer `regeldaten_version` verwirft Zwischenstände und offene Kontrollverläufe; Änderung nur an Klasse B erhöht die Version nicht.
- Forbidden: Darstellungsdaten in Zustand oder Abdruck.
- Guardrail: Fixture `SZ_M` und die Regeldaten `R1_M`, `R2d`, `R2h` liegen in `tests/fixtures/weltdaten/`.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-23, AC-24, AC-26):*

- [ ] `SZ_M` mit nur geänderten Darstellungsdaten geladen: Prüfsumme, Zwischenstände und Regeldaten-Version bleiben gleich.
- [ ] Ein Stand aus `SZ_M`, geladen mit `R2d` (d(1,2) 65 statt 60), legt `leser_test` nach dem Nachholen ab der gespeicherten Spielzeit nur noch 65 ab.
- [ ] Ein Stand aus `SZ_M`, geladen mit `R2h` (Hafen 5 in Region 1, vier Distanzen): `hat_kennung` ist für Häfen 1 bis 5 wahr, der Zustand von `kennung_test` ist gültig, Hafen 5 ist über den Leser lesbar.

---

## Implementation Notes

*Aus dem GDD, Abschnitt Acceptance Criteria (Fixtures):*

`SZ_M` ist das Standardszenario `SZ` des Simulationskerns mit `R1_M` und den Testsystemen `leser_test` und `kennung_test`. Die Folgen für Warteschlange und Eingriffe bei `R2d` prüft AC-47 des Simulationskerns, nicht diese Story. Die Pfade der Kern-Stories sind nach deren Anlage einzutragen.

---

## Out of Scope

- Warteschlange und Eingriffe nach Regeländerung (Simulationskern).

---

## Files

- `tests/fixtures/weltdaten/sz_m.gd`
- `tests/fixtures/weltdaten/regeldaten_varianten.gd`
- `tests/integration/weltdaten/weltdaten_regeldatenwechsel_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_regeldatenwechsel_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md`; Stories aus `production/epics/simulationskern/` (noch nicht angelegt)
- Unlocks: `production/epics/weltdaten/story-025-integration-entfernte-kennung.md`
