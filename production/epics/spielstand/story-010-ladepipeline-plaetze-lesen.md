# Story 010: Ladepipeline Schritte 1 bis 3 — Beanspruchen, Plätze lesen, Platz wählen

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-008`, `TR-spielstand-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9 Schritte 1 bis 3)
**ADR Decision Summary**: Die Ladereihenfolge ist fest: Regeldaten prüfen, Generation beanspruchen, beide Plätze lesen und prüfen, Platz wählen. Vor dem Beanspruchen liest der Spielstand keinen Platz.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Asynchron über Signale des `SpeicherAdapter`; `await` auf Signale, keine Polling-Schleife.

**Control Manifest Rules (Foundation)**:
- Required: Die Ladereihenfolge genau einhalten; kein Journal-Kommando wirkt vor Schritt 11.
- Required: Ein scheiternder Abschnitt lässt das ganze Laden scheitern, ohne ein Byte der Plätze zu ändern.
- Required: Mit Quota- oder Öffnungsfehler siehe Story 022 (L10).

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-22** GIVEN ein Platz mit falscher Kennung und einer mit falscher Länge, WHEN geladen wird, THEN zeigt das Protokoll das Beanspruchen der Generation vor dem ersten Lesen, und die Stub-Systeme erhalten für beide Plätze 0 Aufrufe.
- [ ] **AC-45** GIVEN zwei gültige Plätze mit gleicher Sicherungsnummer und den Generationen 5 und 6 beziehungsweise mit gleicher Generation, WHEN geladen wird, THEN gilt der Platz mit Generation 6 beziehungsweise Platz A.
- [ ] **AC-37** GIVEN ein Platzschreiben, das `FS` beim Verstecken abbricht beziehungsweise nur halb schreibt, WHEN geladen wird, THEN gilt der andere Platz.

---

## Implementation Notes

- Der Aufruf des Weltdaten-Laders (Schritt 1) geht über einen schmalen Port; hier läuft er gegen einen Stub (Epic weltdaten liefert den echten Lader, ADR-0004).
- Die Datenprüfsumme aus Story 008 entscheidet über „gültig“; ein halb geschriebener Platz fällt dadurch durch.

---

## Out of Scope

- Story 014 und 015: Migration der Abschnitte und des Formats (Schritte 4 und 5).
- Story 030: Übernahme durch den Kern (Schritte 7 bis 11).
- Story 022: Datenbank fehlt, Beanspruchen scheitert.

---

## Files

- `src/spielstand/spielstand.gd`
- `src/spielstand/lade_pipeline.gd`
- `tests/integration/spielstand/spielstand_lade_plaetze_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_lade_plaetze_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-004-fake-adapter-kern.md`, `production/epics/spielstand/story-005-fake-adapter-fehlerinjektion.md`, `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`, `production/epics/spielstand/story-008-datenpruefsumme.md`, `production/epics/spielstand/story-009-eigenabschnitte.md`; `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md` (`LadeErgebnis`; falls dort nicht enthalten, klärt `/dev-story` die Story, die es baut)
- Unlocks: Story 014, 015, 022, 030
