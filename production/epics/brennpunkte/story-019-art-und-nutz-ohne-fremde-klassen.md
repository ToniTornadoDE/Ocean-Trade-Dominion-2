# Story 019: `ART_`/`NUTZ_` ohne fremde konkrete Klassen

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt, Sprint 19 Bahn E; angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md`
**ADR Governing Implementation**: ADR-0005 §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18, MITTEL 2: `brennpunkt_katalog.gd` (Z. 212–222) nutzt `SchiffeSystem`, `Liniennetz` und `Engpass` für die Konstanten `ART_` und `NUTZ_`.

---

## Acceptance Criteria

- [x] **AC-1** Brennpunkte bezieht `ART_`/`NUTZ_` nur über `*Api` oder Lesesichten (liniennetz/029, schiffe/036); der Eintrag für Brennpunkte verschwindet aus der Ausnahmeliste von simulationskern/059.
- [x] **AC-2** Katalog-Tests (brennpunkte/009) laufen unverändert grün.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/brennpunkte/brennpunkt_katalog.gd`
- `tests/unit/brennpunkte/brennpunkte_katalog_test.gd`
- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (drei Katalog-Ausnahmen gestrichen, `ERLAUBT["brennpunkte"]` um die drei Apis ergänzt)
- Sonderfreigabe des Koordinators (nur Konstanten-Aliase, Werte unverändert): `src/systeme/schiffe/api/schiffe_api.gd`, `src/systeme/liniennetz/api/liniennetz_api.gd`, `src/systeme/engpass/api/engpass_api.gd`

## Test Evidence

**Story Type**: Logic
**Status**: [x] `brennpunkte_katalog_test.gd::test_api_aliase_gleichen_den_systemen` (rot vor, grün nach der Änderung), Scan-Test grün

## Dependencies

- Depends on: `production/epics/liniennetz/story-029-linie-enums-in-api-und-lesesicht.md`, `production/epics/schiffe/story-036-schiffzustand-und-am-kai-in-lesesicht.md`, `production/epics/brennpunkte/story-009-katalog-und-ziel-linie.md`, `production/epics/simulationskern/story-059-architektur-scan-paragraf-8-alle-systeme.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes

- AC-1: Katalog nennt nur `SchiffeApi`, `LiniennetzApi`, `EngpassApi`; die Scan-Ausnahmen sind gestrichen, der Scan-Test (6 Fälle) ist grün. Der Alias-Test belegt gleiche Werte.
- AC-2: `tests/unit/brennpunkte/` 107 Fälle grün, vorhandene Katalog-Tests unverändert.
- Gesamtsuite: Exit 100, 2939 Fälle, 4 Failures, alle in `simulationskern_doppelte_arten_test.gd::test_ac3_produktive_systeme_starten_in_jeder_anmeldereihenfolge` (`fracht fragt WirtschaftApi von wirtschaft an: vom Host nicht angemeldet`). Fremd (Host/Fracht/Wirtschaft, uncommitted `host_start.gd`, `fracht.gd`), nicht angefasst.
