# Story 031: Fracht ohne fremde Klassen, tiefe Kopie in der Lesesicht, Zählung E

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt Sprint 19, S19-16; zuvor angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md`
**ADR Governing Implementation**: ADR-0005 §3 und §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18: MITTEL 2 (Linie-Enums in `wegplan_cache.gd:66`, `fracht.gd:701`, `704`), NIEDRIG 3 (`fracht_lesesicht.gd:49` kopiert `plaene` flach, §3 verlangt tief), NIEDRIG 4 (Doc in `fracht.gd:716` sagt „zählt in F“, der Code zählt E).

---

## Acceptance Criteria

- [x] **AC-1** Fracht nutzt die Linie-Enums nur über liniennetz/029; der Eintrag für Fracht verschwindet aus der Ausnahmeliste von simulationskern/059.
- [x] **AC-2** Test: Eine `FrachtLesesicht` bleibt unverändert, nachdem der Wegplan neu gerechnet wurde (oder `plaene` wird tief kopiert).
- [x] **AC-3** Doc-Kommentar in `fracht.gd` (heute Z. 716) nennt E. Der GDD-Teil ist Aufgabe S19-A3.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/fracht/**` (geändert: `fracht.gd`, `fracht_lesesicht.gd`, `laden.gd`, `wegplan.gd`, `wegplan_cache.gd`, `api/fracht_api.gd`)
- `tests/unit/fracht/` (geändert: `fracht_lesesicht_wegplan_test.gd`)
- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (ERLAUBT, Ausnahmen)
- `production/epics/fracht/EPIC.md` (Zeile 031)

## Test Evidence

**Story Type**: Logic
**Status**: [x] `tests/unit/fracht/fracht_lesesicht_wegplan_test.gd::test_sicht_bleibt_nach_aenderung_des_wegplans_unveraendert` (AC-2); Scan-Test (AC-1)

## Dependencies

- Depends on: `production/epics/liniennetz/story-029-linie-enums-in-api-und-lesesicht.md`, `production/epics/fracht/story-024-statische-pruefung-ganzzahl-und-ordnung.md`, `production/epics/simulationskern/story-059-architektur-scan-paragraf-8-alle-systeme.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing
**Deviations**: ADVISORY: Ausnahmen `fracht/fracht.gd`, `fracht/laden.gd`, `fracht/api/fracht_api.gd` mit `:Posten` bleiben (Posten ist eine Schiffe-Klasse, keine Api oder Lesesicht trägt sie; Umbau gehört nach schiffe). AC-1 gilt für die Linie-Enums.
**Test Evidence**: Fracht-Test, Scan-Test; Lauf ohne die fremde Datei `simulationskern_erster_fehlertyp_test.gd` (Parse-Fehler Exit 105, Bahn K): 2914 Fälle, 0 Fehler, Exit 0.
**Reviewed by**: self, no independent review
**Own calls**: `Wegplan.kopieren()` neu (tiefe Kopie, Variante 1 von AC-2); `LiniennetzApi` in ERLAUBT für fracht.

## Calls beyond the design
- `Wegplan.kopieren()` und `FrachtLesesicht._plaene_kopieren` (`src/systeme/fracht/`) · kept 2026-12-15
