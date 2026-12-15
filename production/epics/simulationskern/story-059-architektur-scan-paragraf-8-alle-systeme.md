# Story 059: Architektur-Scan ADR-0005 §8 über alle Fachsysteme

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt, Bahn K; angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0005 §8 (kein Fachsystem nutzt die konkrete Klasse eines anderen Fachsystems; nur `*Api` und Lesesichten)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18, Befund MITTEL 2: `brennpunkt_katalog.gd` (Z. 212–222) nutzt `SchiffeSystem`, `Liniennetz` und `Engpass` für `ART_`/`NUTZ_`; Fracht nutzt Linie-Enums (`wegplan_cache.gd:66`, `fracht.gd:701`, `704`). Ein Scan gibt es nur für Liniennetz (`liniennetz_architektur_scan_test.gd`) und Engpass (`engpass_statische_pruefung_test.gd`).

---

## Acceptance Criteria

- [x] **AC-1** Ein Scan-Test liest jede Datei unter `src/systeme/*/` und meldet jeden Bezug auf eine konkrete Klasse eines anderen Fachsystems (Klassenname aus `class_name` der anderen Systemordner).
- [x] **AC-2** Je System steht eine Liste der erlaubten fremden Klassen im Test (nur `*Api`, `*Lesesicht` und gemeinsame Kern-Typen).
- [x] **AC-3** Die heute bekannten Verstöße stehen in einer benannten Ausnahmeliste mit Verweis auf die Story, die sie entfernt (`brennpunkte/019`, `fracht/031`, `engpass/035`). Der Test ist grün; jede neue Abweichung außerhalb der Liste macht ihn rot.
- [x] **AC-4** Ein Testfall prüft, dass ein Eintrag der Ausnahmeliste, der im Code nicht mehr vorkommt, den Test rot macht (die Liste schrumpft nur).

---

## Implementation Notes

- Kein roter Test im Hauptzweig: die Ausnahmeliste trägt die bekannten Befunde, bis die Verschiebe-Stories sie entfernen.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd`
- `production/epics/simulationskern/story-059-architektur-scan-paragraf-8-alle-systeme.md`
- `production/epics/simulationskern/EPIC.md` (Zeile 059)

## Test Evidence

**Story Type**: Logic
**Status**: [x] Test liegt vor und läuft grün (6 Fälle)

## Dependencies

- Depends on: `production/epics/liniennetz/story-027-architektur-scan.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing
**Belege**: AC-1 `..._test.gd::test_ac1_ac3_keine_neue_fremde_klasse_ausser_ausnahmeliste` und `test_ac1_gegenprobe_scan_schlaegt_an`; AC-2 `test_ac2_jedes_system_hat_eine_liste_...` (Konstante `ERLAUBT`); AC-3 derselbe Scan-Fall mit `AUSNAHMEN`; AC-4 `test_ac4_ausnahmeliste_enthaelt_nur_noch_vorkommende_eintraege` und `test_ac4_gegenprobe_...`. Rot zuerst: leere Liste schlug mit 18 Treffern an; ein künstlicher Eintrag ohne Treffer machte AC-4 rot, danach entfernt.
**Deviations**: ADVISORY: Die Liste führt mehr als die Review-Befunde: `Posten` (Schiffe) in Fracht (3 Dateien) und `Linie` in 7 Schiffe-Dateien (inkl. neuem `schiffe_kai.gd` von Bahn S); dafür nennt keine Story die Entfernung. `engpass/035` (Zahl 4) ist kein Klassenbezug, hat also keinen Eintrag. `LadeRegeln` (Datentyp der `EngpassApi`) ist für Fracht erlaubt. Preload-/Load-Pfade fremder Systeme prüft der Scan nicht.
**Test Evidence**: tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd
**Reviewed by**: self, no independent review

## Calls beyond the design
- `ERLAUBT` je System aus der Matrix ADR-0005 §8, jede `*Lesesicht` generell erlaubt (§7) · kept 2026-12-15
- Ausnahmen je (System, Datei, Klasse), nicht je Zeile · kept 2026-12-15
