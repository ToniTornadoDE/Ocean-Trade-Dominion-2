# Story 036: `EngpassPaarSicht.Quelle.wartend_b` an `Fracht.lesesicht` anbinden

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md`
**ADR Governing Implementation**: ADR-0005 §3 und §7

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund engpass/029: `EngpassPaarSicht.Quelle.wartend_b` ist nicht an die Lesesicht von Fracht angebunden (Engpass-Story 019). Review Sprint 18, Empfehlung 1: nach simulationskern/057.

---

## Acceptance Criteria

- [x] **AC-1** Im echten Kern liest Engpass `wartend_b` über das `LesesichtRegister` aus der Fracht-Lesesicht, nicht aus einem Double.
- [x] **AC-2** Integrationstest durch den echten Kern ohne eingespeistes Register: wartende Ladung in B ändert die Paarsicht.
- [x] **AC-3** Fehlt die Lesesicht, meldet Engpass einen benannten Fehler; E steigt um 1.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/fracht/fracht.gd` (Hook `lesesicht(register)`)
- `src/systeme/engpass/engpass.gd` (`RegisterQuelle`, `FEHLER_FRACHT_SICHT_FEHLT`, Hook `lesesicht`)
- `src/systeme/engpass/engpass_register_lesesicht.gd` (neu, Fassade `EngpassRegisterLesesicht`), `engpass_lesesicht.gd` (nur Kopfkommentar)
- `tests/integration/engpass/engpass_register_lesesicht_test.gd` (neu, 5 Tests)
- `tests/integration/engpass/engpass_fracht_lesesicht_test.gd` (neu), `engpass_phasenfolge_test.gd` (leere Quelle gesetzt)
- `src/systeme/engpass/**`
- `tests/integration/engpass/`

## Test Evidence

**Story Type**: Integration
**Status**: [x] `tests/integration/engpass/engpass_fracht_lesesicht_test.gd` (3 Tests, grün); `engpass_register_lesesicht_test.gd` (5 Tests, grün)

## Dependencies

- Depends on: `production/epics/simulationskern/story-057-lesesicht-register-befuellen.md`, `production/epics/engpass/story-029-integration-bremse-und-rueckgabe.md`, `production/epics/engpass/story-019-lesesicht-paar-und-lage.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes

- Ohne gesetzte Quelle (`sicht_quelle_setzen`) wählt Engpass `RegisterQuelle`: `wartend_b` aus `register.sicht(&"fracht")`; fehlt sie, `fehler_melden(&"engpass_fracht_sicht_fehlt", hafen)` und Wert 0. Eine gesetzte Quelle (Tests) hat Vorrang. `linien_am_hafen` und `linie_von` bleiben 0 (Liniennetz-Anbindung nicht Teil dieser Story).
- Der Fehler zählt je Abfrage von `wartend_b` (die Besitzersicht fragt je Hafen). Tests ohne Fracht im Register setzen die leere Quelle (`engpass_phasenfolge_test.gd`).
- Nachtrag 2026-12-15 (Entscheidung des Koordinators): `Engpass.lesesicht(register)` liefert die Fassade `EngpassRegisterLesesicht` (Unterklasse von `Lesesicht`, hält das Modul). `besitzer_sicht(besitzer)` und `paar_sicht(besitzer, hafen)` bauen bei jedem Aufruf neu, ohne Zwischenspeicher. So bleibt der Hook parameterlos (ADR-0005 §3). Datei und Klasse liegen neu, weil `engpass_lesesicht.gd` die Klasse `EngpassPaarSicht` trägt; deren Kopfkommentar ist berichtigt. Belege: `engpass_register_lesesicht_test.gd` (Hook, Neubau je Aufruf, Parameter, kein Schreiben, Fork).
- Der Hook ignoriert `register`: Laufzeit und Fracht-Sicht liest das Modul aus den Lesesichten, die der Kern ihm gab (`nach_laden_ableiten`, im Fork mit dem Register des Forks; im Test belegt).
- **Completed**: 2026-12-15. **Criteria**: 3/3. **Deviations**: none. **Reviewed by**: self (/code-review als Phasen ohne Engine-Helfer, Urteil APPROVED WITH SUGGESTIONS), kein unabhängiger Review. **Test Evidence**: `tests/integration/engpass/engpass_fracht_lesesicht_test.gd`, `engpass_register_lesesicht_test.gd`.
- Calls beyond the design: Klassenname `EngpassRegisterLesesicht` statt `EngpassLesesicht` (Name belegt durch Dateiname) · kept 2026-12-15.
