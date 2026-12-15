# Story 029: Linie-Enums in `LiniennetzApi` bzw. Lesesicht

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (abgeschlossen durch godot-gdscript-specialist, Sprint 19 S19-15; zuvor: angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md`
**ADR Governing Implementation**: ADR-0005 §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18, Empfehlung 2: `Linie.Status` und `Linie.Richtung` werden von Fracht und Brennpunkte direkt aus der Klasse `Linie` gelesen.

---

## Acceptance Criteria

- [x] **AC-1** `Linie.Status` und `Linie.Richtung` sind über `LiniennetzApi` oder die Liniennetz-Lesesicht erreichbar; die Werte bleiben gleich.
- [x] **AC-2** Der Liniennetz-Scan (liniennetz/027) bleibt grün; Prüfsummen unverändert.

---

## Implementation Notes

- Nur Bereitstellen. Die Nutzer stellen in fracht/031 und brennpunkte/019 um.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/liniennetz/**`
- `src/systeme/liniennetz/api/liniennetz_api.gd` (Alias-Konstanten `Status`, `Richtung`)
- `tests/unit/liniennetz/liniennetz_api_enums_test.gd` (neu, samt `.uid`)
- `production/epics/liniennetz/EPIC.md` (Zeile 029)

## Test Evidence

**Story Type**: Logic
**Status**: [x] `tests/unit/liniennetz/liniennetz_api_enums_test.gd` (3 Tests, grün)

## Dependencies

- Depends on: `production/epics/liniennetz/story-027-architektur-scan.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 2/2 passing
**Deviations**: None. Advisory: `LiniennetzApi.Status`/`Richtung` sind Konstanten-Alias auf `Linie.*`, kein eigenes Enum; `Linie` bleibt für bestehende Nutzer gültig (Fracht, Schiffe stellen in fracht/031 und der Schiffe-Bahn um).
**Test Evidence**: `tests/unit/liniennetz/liniennetz_api_enums_test.gd`; rot zuerst (Exit 105, Parse Error), dann grün.
**Reviewed by**: self, no independent review (kein Helper-Agent verfügbar; Phasen von code-review selbst durchlaufen)
**Run result**: N/A — Logic-Story, nichts sichtbar.
**Suite**: Liniennetz-Verzeichnis 145/145 grün; Gesamtlauf ohne `simulationskern_erster_fehlertyp_test.gd` (fremd, Parse Error `Gruendung.FEHLER_STAMMOBJEKT`): 2241 Fälle, 0 Fehler, Exit 0. Voller `run-tests.sh` Exit 105 wegen dieser fremden Datei.
**Scan-Ausnahmen**: keine gestrichen; alle `:Linie`-Einträge gehören Fracht/Schiffe und treffen weiter.

## Calls beyond the design
- Alias per `const Status = Linie.Status` statt Enum-Verschiebung (`liniennetz_api.gd`) · kept 2026-12-15
