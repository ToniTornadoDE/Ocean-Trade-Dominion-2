# Story 034: Mit dem Kern — Ersetzen nach Import

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13, §18)
**ADR Decision Summary**: Das Ersetzen wartet auf einen offenen Journal-Eintrag und lehnt danach jedes Spielerkommando bis zum Neuladen ab; nach dem Neuladen gleicht die Prüfsumme der des Quellgeräts nach Wiedergabe seines Journals.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern und zwei Kern-Instanzen auf `FS`.

**Control Manifest Rules (Foundation)**:
- Required: Das Ersetzen beginnt erst nach Bestätigung, Scheitern oder Fristablauf eines offenen Journal-Eintrags.
- Required: Journal-Einträge des Blocks behalten die Kommandoart als Namen (Befund K1).

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (Rest von AC-31 und AC-33):*

- [ ] **AC-31** (Rest) Nach dem Neuladen gleicht die Prüfsumme des Simulationszustands der des Quellgeräts nach Wiedergabe seines Journals. Scheitert die Journal-Transaktion, werden alte Einträge nicht wiedergegeben, und eine zweite Kern-Instanz meldet „woanders geöffnet“.
- [ ] **AC-33** GIVEN ein offener Journal-Eintrag beim Bestätigen des Imports, WHEN ersetzt wird, THEN beginnt das Ersetzen erst nach Bestätigung, Scheitern oder Fristablauf des Eintrags, und danach wird jedes Spielerkommando bis zum Neuladen abgelehnt.

---

## Implementation Notes

- Die Prüfsumme des Quellgeräts entsteht im Test aus einem zweiten Kern auf einem zweiten `FS`; kein Zugriff auf Kern-Interna.

---

## Out of Scope

- Story 019, 020: Ablauf und Scheitern allein auf dem Spielstand.

---

## Files

- `tests/integration/spielstand/spielstand_kern_ersetzen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_ersetzen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-019-ersetzen-ablauf.md`, `production/epics/spielstand/story-020-ersetzen-scheitert.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`, `production/epics/spielstand/story-018-import-vergleich.md`
- Unlocks: Story 043
