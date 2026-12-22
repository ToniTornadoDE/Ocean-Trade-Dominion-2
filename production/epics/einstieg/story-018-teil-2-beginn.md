# Story 018: Teil 2: Beginn und erster Schritt

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 9 und 10; AC-9, AC-10, AC-17, AC-18, AC-19)
**UX**: `design/ux/einstieg.md` (T2-1 je Art; EI-UX-AC-22)
**Requirement**: `TR-einstieg-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Startbedingung von Teil 2 ist gebaut (Story 009), aber der Host baut und füttert sie nicht. Diese Story schließt sie an und zeigt T2-1.

**ADR Governing Implementation**: ADR-0013 (Wartezeit aus `NachweisSchliesszeiten`); ADR-0007 §2 (Einstieg liest nur Lesesichten und hält nie `KommandoPort`), §7 (zentrale `EingabeSperre`)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1 Beginn (GDD AC-9, AC-10, AC-19).** Mit echten Quellen im Host beginnt Teil 2 zu den vier Prüfzeitpunkten aus Regel 9 mit dem ersten passenden Brennpunkt, nach einem Nachweis erst nach dem Schließen.
- [x] **AC-2 Text je Art (EI-UX-AC-22).** T2-1 zeigt je Art wörtlich den Text der UX-Tabelle „T2-1 je Art“.
- [x] **AC-3 Element (GDD AC-17).** Der Ring umgibt die Marke. Ohne Rechteck steht die Textkarte ohne Ring. Aus der Nahsicht ruft der Einstieg vorher „Welt“.
- [x] **AC-4 Brennpunkt verschwindet (GDD AC-18).** Fällt er vor „Weiter ›“ aus der Liste, endet der Schritt, und `teil2_fertig` bleibt false.

---

## Implementation Notes

- „Bearbeitet“ kommt heute nicht in der Oberfläche an: jeder gemeldete Brennpunkt gilt dort als offen. Vor der Umsetzung mit Brennpunkte und Entscheidungs-Oberfläche klären.

---

## Out of Scope

- T2-2 (Story 019)

---

## Files

- `src/host/host_teil2.gd` (neu)
- `src/anzeige/einstieg/einstieg_teil2.gd` (neu)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_teil2_test.gd` — must exist and pass
- `production/qa/evidence/ei-t2-1.png`

**Status**: belegt. `tests/integration/host/host_teil2_test.gd` (Fälle `test_018_*`) und `tests/unit/einstieg/einstieg_teil2_test.gd`, grün; Bild `ei-t2-1.png`. Hinweis zu AC-3: Nur der Engpass hat eine Marke; beim Frachtberg umgibt der Ring den Hafen, bei den übrigen Arten die Linie.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-014-teil-1-im-host.md`, `production/epics/einstieg/story-009-startbedingung-teil-2.md`
- Unlocks: Story 019
