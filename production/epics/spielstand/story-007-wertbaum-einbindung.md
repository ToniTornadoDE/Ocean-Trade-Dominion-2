# Story 007: Wertbaum-Einbindung — Kodierfehler im Platzschreiben und int64 im Platz

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-002`, `TR-spielstand-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§7, Implementation Guidelines)
**ADR Decision Summary**: Ein Fließkommawert oder gemischte Tabellenschlüssel lassen das Kodieren scheitern; System und Schlüssel werden protokolliert. Der Spielstand bildet das auf „Platzschreiben gescheitert“ und „nicht gesichert“ ab.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: GDScript `float` ist ein eigener Typ; den Kodierer baut `production/epics/simulationskern/story-001-wertbaum-kodierer.md`, diese Story baut ihn nicht nach.

**Control Manifest Rules (Foundation)**:
- Required: Ein Fließkommawert oder gemischte Tabellenschlüssel lassen das Kodieren scheitern; System und Schlüssel werden protokolliert.
- Required: Kodieren beginnt am Ereignisrand.
- Forbidden: Nie `Dictionary`-Iteration im Kern.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story. AC-01 und der Kodierer-Teil von AC-02 und AC-04 gehören zu Kern-Story 001 und stehen hier nicht noch einmal:*

- [ ] **AC-04** (Spielstand-Teil) GIVEN ein Wertbaum mit einer Tabelle aus Ganzzahl- und Text-Schlüsseln beziehungsweise mit einem Fließkommawert in einem Systemabschnitt, WHEN ein Platz gebaut wird, THEN scheitert das Kodieren, das Platzschreiben gilt als gescheitert, „nicht gesichert“ ist gesetzt, und das Protokoll nennt System und Schlüssel.
- [ ] **AC-01** (im Platz) Ein Abschnitt mit der Tabelle {"b": 2^62+1, "a": −1} kommt aus einem gebauten und wieder gelesenen Platz bitgleich zurück (Gegenstück zum Kodierer-Test der Kern-Story 001, hier auf Platzebene).

---

## Implementation Notes

- Der Spielstand ruft den Kodierer aus `src/gemeinsam/wertbaum/` auf und wertet dessen Fehlerrückgabe (Fehler mit Pfad) aus; er baut keinen zweiten Kodierer.
- Das Setzen von „nicht gesichert“ im Schreibablauf liegt in Story 012; hier genügt die Fehlerabbildung und das Protokoll.

---

## Out of Scope

- Kern-Story 001: Kodierer und Dekodierer selbst.
- Story 006: Kopf, Abschnittsrahmen, `ST`.
- Story 012: Zustandswechsel im Schreibablauf.

---

## Files

- `src/spielstand/platz_format.gd`
- `tests/unit/spielstand/spielstand_wertbaum_einbindung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_wertbaum_einbindung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`, `production/epics/simulationskern/story-001-wertbaum-kodierer.md`
- Unlocks: Story 012, 014
