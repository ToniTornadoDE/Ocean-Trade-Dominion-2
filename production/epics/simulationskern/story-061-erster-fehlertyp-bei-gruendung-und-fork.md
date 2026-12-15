# Story 061: Gründung und Fork erfassen den ersten Fehlertyp

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (Umsetzung und Abschluss; vorher: angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0005 (FehlerPort); simulationskern/046

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Älterer Sprintende-Befund: Beim Start hält der Kern den ersten Fehlertyp fest, bei `welt_gruenden` und im `KernFork` nicht.

---

## Acceptance Criteria

- [x] **AC-1** `welt_gruenden` hält den ersten Fehlertyp fest, der während der Gründung gemeldet wird, genauso wie der Start.
- [x] **AC-2** Der `KernFork` hält seinen ersten Fehlertyp getrennt vom Hauptverlauf fest.
- [x] **AC-3** Je ein Testfall für Gründung und Fork; der Starttest bleibt unverändert grün.

---

## Implementation Notes

- Kann das doppelte Test-Setup mit dem Helfer unter `tests/support/` (Aufgabe S19-A8) zusammenlegen.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/kern/**`
- `tests/unit/simulationskern/`
- `src/kern/gruendung.gd` (FEHLER_STAMMOBJEKT, Bindung an FehlerPort)
- `src/kern/gruendung_ablauf.gd` (Bindung liefert FehlerPort)
- `src/kern/kern.gd` (eine Zeile: `welt_bindung_setzen(besitz, fehler_port)`)
- `tests/unit/simulationskern/simulationskern_erster_fehlertyp_test.gd` (neu)

## Test Evidence

**Story Type**: Logic
**Status**: [x] `tests/unit/simulationskern/simulationskern_erster_fehlertyp_test.gd` (2 Tests grün)

## Dependencies

- Depends on: `production/epics/simulationskern/story-056-folgeplan-und-stammobjekt-bei-gruendung.md`, `production/epics/simulationskern/story-046-kern-fehler-melden.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing. AC-1: `test_ac1_gruendung_haelt_den_ersten_fehlertyp_fest`; AC-2: `test_ac2_fork_haelt_seinen_ersten_fehlertyp_getrennt_vom_hauptverlauf`; AC-3: beide Tests, Starttest (`simulationskern_gruendung_stammobjekt_test`, `..._review16_test`) unverändert grün.
**Deviations**: None. AC-2 war im Code schon erfüllt (der Fork hat einen eigenen FehlerPort); der Test sichert es nur ab. Der Lücke lag bei der Gründung: `Gruendung` zählte E direkt am Fehlerzähler, ohne Art.
**Test Evidence**: tests/unit/simulationskern/simulationskern_erster_fehlertyp_test.gd (erst rot: Parse-Fehler Exit 105, dann grün)
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt, kein Engine-Helfer)
**Suite**: Gesamtsuite Exit 100, 21 Fehlschläge in fremden Tests (fracht/weltdaten/host/fork_verdrahtung/doppelte_arten; Ursache u. a. "fracht fragt WirtschaftApi von wirtschaft an: vom Host nicht angemeldet" und geänderte Regeldaten). Nicht von dieser Story.
**Offen**: S19-A8 (Helfer unter tests/support/) nicht begonnen (Rundenlimit).

## Calls beyond the design
- Art `gruendung_stammobjekt_nicht_vergeben`, Schlüssel = Besitzer (`src/kern/gruendung.gd`); die Story nennt keinen Namen. · kept 2026-12-15
