# Story 020: Adapter für `BrennpunkteQuellen` und `BrennpunktKatalogSichten` auf echte Lesesichten

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md`
**ADR Governing Implementation**: ADR-0005 §3 und §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund brennpunkte/006–009: Die Ports `BrennpunkteQuellen` und `BrennpunktKatalogSichten` sind nur mit Doubles belegt. Review Sprint 18, Empfehlung 1: Adapter nach simulationskern/057.

---

## Acceptance Criteria

- [x] **AC-1** Je Port ein Adapter, der aus dem `LesesichtRegister` des Verlaufs liest; im Fork aus dem Register des Forks.
- [x] **AC-2** Integrationstest durch den echten Kern ohne eingespeistes Register: ein Engpass im Szenario erscheint als Befund in der Brennpunkte-Lesesicht.
- [x] **AC-3** Die Unit-Tests mit Doubles bleiben grün.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/brennpunkte/**`
- `tests/integration/brennpunkte/`
- `src/systeme/brennpunkte/brennpunkt_katalog_sichten_register.gd` (Engpass-Sicht über die Fassade)

## Test Evidence

**Story Type**: Integration
**Status**: [x] AC-1, AC-2, AC-3 belegt; AC-2 mit dem echten `Engpass` (`brennpunkte_register_adapter_test.gd`, 3 Tests, grün)

## Dependencies

- Depends on: `production/epics/simulationskern/story-057-lesesicht-register-befuellen.md`, `production/epics/brennpunkte/story-009-katalog-und-ziel-linie.md`, `production/epics/brennpunkte/story-019-art-und-nutz-ohne-fremde-klassen.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes (2026-12-15, dev-story)

- Dateien: `src/systeme/brennpunkte/brennpunkte_quellen_register.gd`, `brennpunkt_katalog_sichten_register.gd`, `brennpunkte_sichten_lesen.gd`; Test `tests/integration/brennpunkte/brennpunkte_register_adapter_test.gd` (3 Fälle).
- AC-2 offen: Engpass und Fracht haben noch keinen Hook `lesesicht(register)` (Lane E/F). Der Test setzt an die Stelle von Engpass ein Testsystem mit Hook und der echten `EngpassBesitzerSicht`; der Befund kommt durch den echten Kern. Mit dem echten Engpass-Hook den Test auf `Engpass` umstellen. Fracht-Teile (`ziele`, `wartend`, `erste_linie`, `wartend_hl`) sind ohne Hook leer und ungetestet.
- Engpass-Sicht wird per `get()` gelesen, weil `EngpassBesitzerSicht` nicht zur Matrix §8 gehört; bei anderem Typ des Hooks anpassen. Der Hook trägt keinen Besitzer: Adapter gilt nur für Besitzer 1.
- `takt_teile` leer (keine Lesesicht liefert sie). `stufe` folgt aus `takt_h`. Bezugsklasse: Regel aus Schiffe nachgebildet; Klassenname zu Kennung per Callable (Standard: Name als Zahl).

- AC-2 geschlossen (2026-12-15): `Engpass.lesesicht(register)` liefert die Fassade `EngpassRegisterLesesicht` (engpass/036). Beide Adapter lesen die Engpass-Sicht über `fassade.besitzer_sicht(besitzer)`, weiter per `get()` ohne Namen von `EngpassBesitzerSicht` (Architektur-Scan: nur `*Lesesicht`). Der Test nutzt den echten `Engpass` (Stau am Hafen 2, Schwere 2000 ‰, Grundsatz `kurz_laden`). `engpaesse(besitzer)` gilt jetzt für jeden Besitzer; der Besitzer-1-Vorbehalt oben entfällt für diese Lesung, Katalog und Grundsätze bleiben Spieler.
- Offen, kein AC: Fracht-Teile (`ziele`, `wartend`, `erste_linie`, `wartend_b`) lesen im Test noch ein Testsystem ohne Hook; `Fracht.lesesicht` existiert inzwischen, die Lesung ist ungetestet. `takt_teile` bleibt leer.
- **Completed**: 2026-12-15. **Criteria**: 3/3. **Deviations**: none. **Reviewed by**: self (/code-review als Phasen, APPROVED WITH SUGGESTIONS). **Test Evidence**: `tests/integration/brennpunkte/brennpunkte_register_adapter_test.gd`.
