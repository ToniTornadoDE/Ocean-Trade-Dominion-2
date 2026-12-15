# Story 059: Architektur-Scan ADR-0005 §8 über alle Fachsysteme

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0005 §8 (kein Fachsystem nutzt die konkrete Klasse eines anderen Fachsystems; nur `*Api` und Lesesichten)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18, Befund MITTEL 2: `brennpunkt_katalog.gd` (Z. 212–222) nutzt `SchiffeSystem`, `Liniennetz` und `Engpass` für `ART_`/`NUTZ_`; Fracht nutzt Linie-Enums (`wegplan_cache.gd:66`, `fracht.gd:701`, `704`). Ein Scan gibt es nur für Liniennetz (`liniennetz_architektur_scan_test.gd`) und Engpass (`engpass_statische_pruefung_test.gd`).

---

## Acceptance Criteria

- [ ] **AC-1** Ein Scan-Test liest jede Datei unter `src/systeme/*/` und meldet jeden Bezug auf eine konkrete Klasse eines anderen Fachsystems (Klassenname aus `class_name` der anderen Systemordner).
- [ ] **AC-2** Je System steht eine Liste der erlaubten fremden Klassen im Test (nur `*Api`, `*Lesesicht` und gemeinsame Kern-Typen).
- [ ] **AC-3** Die heute bekannten Verstöße stehen in einer benannten Ausnahmeliste mit Verweis auf die Story, die sie entfernt (`brennpunkte/019`, `fracht/031`, `engpass/035`). Der Test ist grün; jede neue Abweichung außerhalb der Liste macht ihn rot.
- [ ] **AC-4** Ein Testfall prüft, dass ein Eintrag der Ausnahmeliste, der im Code nicht mehr vorkommt, den Test rot macht (die Liste schrumpft nur).

---

## Implementation Notes

- Kein roter Test im Hauptzweig: die Ausnahmeliste trägt die bekannten Befunde, bis die Verschiebe-Stories sie entfernen.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd`

## Test Evidence

**Story Type**: Logic
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/liniennetz/story-027-architektur-scan.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
