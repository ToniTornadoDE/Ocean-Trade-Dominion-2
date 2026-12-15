# Story 035: Am Kai über `SchiffeLesesicht.am_kai()` statt Zahl 4

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt, Sprint 19 Bahn E; angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md`
**ADR Governing Implementation**: ADR-0005 §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund engpass/022: `ZUSTAND_AM_KAI = 4` steht als Zahl in Engpass. Bricht still, wenn Schiffe die Zustände neu ordnet.

---

## Acceptance Criteria

- [x] **AC-1** Engpass fragt „Schiff am Kai“ über `SchiffeLesesicht.am_kai()`; die Konstante 4 entfällt.
- [x] **AC-2** Der Scan von Engpass (engpass/024) und simulationskern/059 bleiben grün; die Ausnahme für Engpass entfällt.
- [x] **AC-3** engpass/022-Tests laufen unverändert grün.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/engpass/engpass.gd` (Konstante `ZUSTAND_AM_KAI` entfällt; `_liegt_am_kai` und `belegt_verstoesse` fragen `SchiffeLesesicht.am_kai()`)
- `tests/unit/engpass/engpass_invariante_test.gd` (Sicht-Double überschreibt `am_kai()`; Test des Zahlenwerts entfällt)
- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (nur Kommentar zu engpass/035 entfernt; es gab nie einen Ausnahme-Eintrag für Engpass)

## Test Evidence

**Story Type**: Logic
**Status**: [x] grün: `tests/unit/engpass/` 182 Fälle, Scan-Test 6 Fälle, `tests/integration/*` je Ordner grün

## Dependencies

- Depends on: `production/epics/schiffe/story-036-schiffzustand-und-am-kai-in-lesesicht.md`, `production/epics/engpass/story-022-invariante-belegt.md`, `production/epics/simulationskern/story-059-architektur-scan-paragraf-8-alle-systeme.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes

- AC-1: `engpass_invariante_test.gd` (Double mit abweichendem Zustandswert, nur `am_kai()` sagt wahr; rot vor der Änderung, grün danach). AC-2: Scan-Test grün. AC-3: alle engpass-Unit-Tests grün.
- Abweichung: Der Scan hatte keinen Eintrag für Engpass (er sieht die Zahl 4 nicht); gestrichen wurde nur der Kommentar.
- Gesamtsuite `run-tests.sh`: Exit 105 durch fremden Parse-Fehler in `simulationskern_erster_fehlertyp_test.gd` (`Gruendung.FEHLER_STAMMOBJEKT`, Bahn K).
