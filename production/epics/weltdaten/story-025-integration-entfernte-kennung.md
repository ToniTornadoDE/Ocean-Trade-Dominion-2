# Story 025: Integration, entfernte Kennung in Zustand und Kommando

> **Epic**: Weltdaten
> **Status**: Blocked — BLOCKED: braucht Kern-Laden, Migration, Journal-Nachholen und Export; deren Stories im Simulationskern- und Spielstand-Epic sind noch nicht angelegt und gebaut
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-012`, `TR-weltdaten-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat; ADR-0002: Spielstand und Speicher-Port
**ADR Decision Summary**: Fachsysteme prüfen Kennungen in ihren Migrationen und bei Kommandos über `hat_kennung` (ADR-0002, Schritte 5 und 11). Eine entfernte Kennung im Zustand ergibt „Migration gescheitert“ ohne Teil-Laden; im geloggten Kommando wird das Kommando verworfen und sein Eingriff lautet „nicht ermittelt (Regeländerung)“.
**ADR Version**: 2026-11-23 (ADR-0004); ADR-0002 `Last Verified` 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless mit Fake-Uhr; kein Browser nötig.

**Control Manifest Rules (this layer)**:
- Required: Kennungen werden beim Laden über `hat_kennung` geprüft; Einträge werden nur ergänzt, nie wiederverwendet.
- Forbidden: Teil-Laden bei gescheiterter Migration; Veränderung beider Spielstandplätze.
- Guardrail: Fixtures `R2o` (Hafen 4 mit drei Distanzen entfernt) und `SZ_M` liegen in `tests/fixtures/weltdaten/`.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-25, AC-29):*

- [ ] Ein Stand aus `SZ_M`, dessen `kennung_test` Hafen 4 hält, geladen mit `R2o` ohne Migration, endet im Fall „Migration gescheitert“ mit Export; beide Plätze bleiben bytegleich.
- [ ] Ein Journal-Eintrag aus `SZ_M` mit einem Kommando auf Hafen 4, geladen mit `R2o` und einer Migration für den Zustand, wird beim Nachholen verworfen; E bleibt unverändert, und der Eingriff lautet „nicht ermittelt (Regeländerung)“.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 4 und GDD Edge Cases („Spielstände und neue Versionen“):*

Beide Fälle nutzen die Testsysteme aus Story 024. Die Fachsystem-seitige Prüfung leisten die Epics der jeweiligen Systeme; diese Story prüft den Vertrag am Testsystem `kennung_test`.

---

## Out of Scope

- Migrationen echter Fachsysteme.

---

## Files

- `tests/fixtures/weltdaten/regeldaten_varianten.gd`
- `tests/integration/weltdaten/weltdaten_entfernte_kennung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_entfernte_kennung_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-007-welt-leser.md`, `production/epics/weltdaten/story-024-integration-regeldatenwechsel.md`; Stories aus `production/epics/simulationskern/` und `production/epics/spielstand/` (noch nicht angelegt)
- Unlocks: None
