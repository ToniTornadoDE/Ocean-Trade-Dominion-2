# Story 014: Ladepipeline Schritt 5 — Abschnitte prüfen und migrieren

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-009`, `TR-spielstand-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8, §9 Schritt 5)
**ADR Decision Summary**: Abschnitte werden auf einer Kopie Version für Version migriert (`n → n+1`); eine neuere Version oder ein unbekannter Schlüssel meldet „Bitte aktualisieren“; ein fehlender Systemabschnitt lädt nur mit ausdrücklich vorgesehener Migration. Scheitert ein Abschnitt, scheitert das ganze Laden.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kopieren mit `duplicate(true)`; Migrationen ändern nie den Zustand der Quelle.

**Control Manifest Rules (Foundation)**:
- Required: Migrationen laufen auf einer Kopie; ein scheiternder Abschnitt lässt das ganze Laden scheitern, ohne ein Byte der Plätze zu ändern.
- Required: Fehlt der Abschnitt eines Fachsystems, legt das System seinen Startzustand nur an, wenn seine Migration das ausdrücklich vorsieht.
- Forbidden: Nie eine KI nachträglich anlegen, wenn einer Welt das KI-Konto fehlt.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-23** GIVEN ein Platz mit `alpha` Version 1, mit `alpha` Version 3, ohne `beta` mit beziehungsweise ohne vorgesehene Migration, ohne `messung`, ohne `logbuch`, ohne Eintrag `prognose` in `verwaltung` oder mit dem unbekannten Schlüssel `gamma`, WHEN geladen wird, THEN läuft die Migration 1→2 von `alpha` genau einmal; `alpha` Version 3 und `gamma` ergeben „Bitte aktualisieren“; `beta` fehlt mit vorgesehener Migration: Laden mit dem Startzustand von `beta`; `beta` fehlt ohne Migration: Laden scheitert; `messung`, `logbuch` und `prognose` fehlen: Laden mit leerem Wert beziehungsweise leerer Ablage. In jedem Fall des Scheiterns ist kein System teilweise geladen.

---

## Implementation Notes

- Die Eigenabschnitte `messung` und `logbuch` laufen über `EigenabschnittQuelle.migrieren` und `leer` (Story 009), nicht über den Kern.
- Der Weg zum Kern (`abschnitt_lesen` auf Kopie, ADR-0005 §2) wird erst in Story 030 verdrahtet; hier laufen Stub-Systeme.
- Das Journal wird in diesem Schritt noch nicht angewendet (Schritt 6, Wirkung erst ab Schritt 11).

---

## Out of Scope

- Story 015: Formatmigration (zuerst, vor allen Abschnitten).
- Story 030: Übernahme durch den Kern.

---

## Files

- `src/spielstand/lade_pipeline.gd`
- `src/spielstand/abschnitt_migration.gd`
- `tests/integration/spielstand/spielstand_abschnittsmigration_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_abschnittsmigration_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-009-eigenabschnitte.md`, `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`, `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`
- Unlocks: Story 015, 030
