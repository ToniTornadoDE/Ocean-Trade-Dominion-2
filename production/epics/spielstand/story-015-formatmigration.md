# Story 015: Ladepipeline Schritt 4 — Formatmigration

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8, §9 Schritt 4)
**ADR Decision Summary**: Die Formatversion ist von der Schema-Version getrennt und wird vom Spielstand selbst zuerst migriert, vor allen Abschnitten. Eine neuere Formatversion meldet „Bitte aktualisieren“, ohne ein Byte zu ändern.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Byte-Logik.

**Control Manifest Rules (Foundation)**:
- Required: Die Formatversion migriert der Spielstand selbst vor allen Abschnitten.
- Required: Ein Platz älterer Formatversion ohne das Feld Sicherungszeit erhält bei der Formatmigration 0, angezeigt als „unbekannt“.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-25** GIVEN eine ältere beziehungsweise neuere Formatversion bei gleicher Schema-Version, WHEN geladen wird, THEN läuft im ersten Fall die Formatmigration vor allen Abschnittsmigrationen, und fehlt dem älteren Kopf die Sicherungszeit, trägt der migrierte Platz 0, angezeigt als „unbekannt“; im zweiten erscheint „Bitte aktualisieren“, und beide Plätze bleiben bytegleich.

---

## Implementation Notes

- Eine Fixture mit einem älteren Kopf (zehn int64-Felder statt elf) entsteht als Hilfsfunktion in `tests/fixtures/spielstand/`; sie ist kein zweites Golden-File.
- Der Zeitpunkt, an dem der migrierte Platz zurückgeschrieben wird, ist Story 030 (AC-24).

---

## Out of Scope

- Story 014: Abschnittsmigration.
- Story 030: Plätze bleiben bis zur ersten Sicherung bytegleich.

---

## Files

- `src/spielstand/format_migration.gd`
- `tests/integration/spielstand/spielstand_formatmigration_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_formatmigration_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-014-abschnittsmigration.md`
- Unlocks: Story 030
