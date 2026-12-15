# Story 036: `SchiffZustand` und `am_kai()` in die Lesesicht

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt, Sprint 19 S19-12; zuvor: angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md`
**ADR Governing Implementation**: ADR-0005 §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18, Empfehlung 2, und Befund engpass/022: Engpass führt `ZUSTAND_AM_KAI = 4` als Zahl, weil der Scan `SchiffZustand` verbietet. Sauber ist ein Zugang über die Lesesicht. Review NIEDRIG 5: `schiffe_lesesicht.gd:48` kopiert den ganzen Abschnitt je Aufbau.

---

## Acceptance Criteria

- [x] **AC-1** `SchiffeLesesicht` bietet `am_kai(schiff)` und die Zustandswerte als eigene Konstanten an; fremde Systeme brauchen `SchiffZustand` nicht mehr.
- [x] **AC-2** Werte und Prüfsumme bleiben unverändert (Golden-Run-Fixtures grün).
- [x] **AC-3** Kosten des Aufbaus von `SchiffeLesesicht` gemessen und in den Completion Notes; ein Umbau nur bei Befund.

---

## Implementation Notes

- Liefert die Grundlage für engpass/035 und brennpunkte/019.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/schiffe/**`
- `tests/unit/schiffe/`
- `src/systeme/schiffe/schiffe_lesesicht.gd` (geändert)
- `tests/unit/schiffe/schiffe_lesesicht_zustand_test.gd` (neu)
- `production/epics/schiffe/EPIC.md` (Zeile 036)

## Test Evidence

**Story Type**: Logic
**Status**: [x] `tests/unit/schiffe/schiffe_lesesicht_zustand_test.gd` (3 Tests grün)

## Dependencies

- Depends on: `production/epics/schiffe/story-030-lesesicht.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing
**Deviations**: None
**Test Evidence**: `tests/unit/schiffe/schiffe_lesesicht_zustand_test.gd`
**Reviewed by**: self (/code-review nach SKILL.md: APPROVED WITH SUGGESTIONS; kein unabhängiger Helfer)

- AC-1: `SchiffeLesesicht.ZUSTAND_*` (sechs `int`-Konstanten, gleich den Enum-Werten) und `am_kai(schiff: int) -> bool` (Schiff über `quelle`; fehlendes Schiff: `false`). `SchiffZustand` und `SchiffSicht.zustand` unverändert; alte Namen laufen weiter.
- AC-2: Nur Konstanten und eine lesende Methode; kein Schreibpfad, keine Änderung an Abschnitt oder Prüfsumme. Die Schiffe-Tests (inkl. Golden-Run) laufen grün.
- AC-3: Messung (Debug-Build, headless, 100 Aufbauten je Größe, abzüglich Fixture-Kosten von ca. 1,4 ms): 50 Schiffe ca. 0,3 ms, 200 Schiffe ca. 1,2 ms, 500 Schiffe ca. 3,0 ms je Aufbau (ca. 6 µs je Schiff, linear; die tiefe Kopie in `aufbauen` dominiert). Kein Befund, kein Umbau: der Aufbau erfolgt je Snapshot, nicht je Frame. Die Messung lief in einer Wegwerf-Testdatei, nicht dauerhaft im Test (keine zeitabhängigen Assertions).
- Eigene Entscheidung: `am_kai` nimmt die `quelle` (int), nicht eine `SchiffSicht`; so braucht der Aufrufer weder die Klasse noch eine Kopie. Die Konstanten sind `int`, weil fremde Systeme `SchiffSicht.zustand` (Enum) ohne `SchiffZustand` vergleichen.
- Scan `simulationskern_architektur_scan_systeme_test.gd`: nicht geändert; es gibt keine Ausnahme, die diese Änderung entfernt (engpass/035 ist kein Klassenbezug).
- Offen für engpass/035: `Engpass.ZUSTAND_AM_KAI` und der Test `engpass_invariante_test.gd` auf `SchiffeLesesicht.am_kai()` bzw. `ZUSTAND_AM_KAI` umstellen.
