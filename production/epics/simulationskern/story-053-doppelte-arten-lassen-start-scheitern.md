# Story 053: Doppelte Kommando- und Ereignisarten lassen den Start scheitern

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (Abschnitt Kommandoarten: der Kern „lässt doppelte Arten beim Start scheitern“)
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: LOW

**Herkunft**: Koordinator 2026-12-14 nach Empfehlung, aus dem Review von schiffe/007. Heute behalten `KommandoDienst` (`kommando_dienst.gd` um Zeile 101) und `EreignisLauf` (`ereignis_lauf.gd` um Zeile 64) still das erste System; `Kern._ordnung_pruefen` prüft nur Schlüssel. Das verletzt ADR-0005.

---

## Acceptance Criteria

- [x] **AC-1** GIVEN zwei angemeldete Fachsysteme, die dieselbe Kommandoart registrieren, WHEN `Kern.starten` läuft, THEN scheitert der Start, `startfehler()` nennt die Art und beide Systeme, und kein System wurde registriert.
- [x] **AC-2** GIVEN zwei Fachsysteme mit derselben Ereignisart, WHEN `Kern.starten` läuft, THEN scheitert der Start ebenso mit Nennung.
- [x] **AC-3** GIVEN alle produktiven Fachsysteme (Liniennetz, Fracht, Schiffe, Wirtschaft) in jeder Anmeldereihenfolge, WHEN gestartet wird, THEN gelingt der Start.

---

## Files

- `src/kern/kern.gd` (`starten`, neben `_ordnung_pruefen`)
- `src/kern/kommando_dienst.gd`
- `src/kern/ereignis_lauf.gd`
- `tests/unit/simulationskern/simulationskern_doppelte_arten_test.gd`

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_doppelte_arten_test.gd` — must exist and pass

**Status**: [x] Created, passes

---

## Dependencies

- Depends on: `production/epics/schiffe/story-007-modulhuelle-api-und-anmeldung.md`
- Unlocks: Live-Freigabe

## Completion Notes

- Prüfung in `Kern._arten_pruefen` (aus `_ordnung_pruefen`), vor Verdrahtung und vor `_geordnet`; Meldung nennt Art und beide Schlüssel. `KommandoDienst`/`EreignisLauf` unverändert: sie sehen nur noch geprüfte Systemlisten.
- Gleiche Art als Kommando und als Ereignis ist erlaubt (getrennte Räume).
- Suite: 1562 Tests, Exit 0.
