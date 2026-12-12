# Story 032: Laden scheitert ganz und Klasse-B-Änderung

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Edge Cases „Spielstand und Regeldaten“)
**Requirement**: `TR-kern-011`, `TR-kern-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ist die Schema-Version neuer als der Build, scheitert ein Systemschlüssel oder entfällt eine Ereignisart ohne Migration, oder haben die Regeldaten Phase 255, bleibt der Kern in Laden, kein System ist teilweise geladen, und beide Plätze bleiben bytegleich. Eine geänderte Klasse-B-Datei ändert Prüfsumme, Zwischenstände und Regeldaten-Version nicht.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8 Migration); ADR-0004: Regeldaten, Weltdaten und Datenformat (§5, §9)
**ADR Decision Summary**: Migrationen laufen auf einer Kopie, Abschnitt für Abschnitt; ein scheiternder Abschnitt lässt das ganze Laden scheitern. Klasse B ist nicht Teil von Version und Abdruck.
**ADR Version**: 2026-12-12 (ADR-0002), 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Die Bytegleichheit der Plätze prüft der Test am Fake-Speicher.

**Control Manifest Rules (this layer)**:
- Required: Ein scheiternder Abschnitt lässt das ganze Laden scheitern, ohne ein Byte der Plätze zu ändern
- Required: Eine Änderung nur an Klasse B erhöht `regeldaten_version` nicht
- Forbidden: teilweise geladener Zustand

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-46** GIVEN ein Stand mit neuerer Schema-Version, einem scheiternden Systemschlüssel beziehungsweise einer entfallenen Ereignisart ohne Migration, oder Regeldaten mit Phase 255, WHEN geladen wird, THEN bleibt der Kern in Laden, kein System ist teilweise geladen, und beide Plätze bleiben bytegleich.
- [ ] **AC-48** GIVEN `SZ` und eine geänderte Klasse-B-Datei, WHEN geladen wird, THEN bleiben Prüfsumme, Zwischenstände und Regeldaten-Version gleich.

---

## Implementation Notes

- Die Prüfung „Phase 255 in Regeldaten“ gehört dem Lader (Weltdaten-Epic); der Kern lehnt das Laden bei einer entsprechenden Meldung ab. Prüfe vor dem Bauen, welcher Epic die Meldung liefert (offener Punkt).
- Drei Teilfälle von AC-46 sind drei Testfunktionen mit je einer Gegenprobe.

---

## Out of Scope

- Story 041: geänderte Regeldaten (Klasse A) beim Laden
- Spielstand-Epic: Migrationsketten der Abschnitte

---

## Files

- `src/kern/laden.gd` (Fehlerwege)
- `tests/integration/simulationskern/simulationskern_laden_scheitert_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_laden_scheitert_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-029-laden-und-platzwahl.md`
- Unlocks: `story-041-regeldaten-aenderung-beim-laden.md`
