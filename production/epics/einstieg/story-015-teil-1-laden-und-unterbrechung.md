# Story 015: Teil 1 nach dem Laden und nach Unterbrechungen

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 9, Absatz „Schließen abwarten“; Edge Cases `teil1_fertig` false, Unterbrechungen; AC-15, AC-16, AC-20)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-17, -26)
**Requirement**: `TR-einstieg-007`, `TR-einstieg-008`; für die Schrittfolge selbst gibt es keine TR-ID (Lücke, siehe EPIC.md)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Wer die App in Teil 1 schließt, bekommt ihn heute nie wieder: Nach dem Laden (L1) ist der Einstieg sofort Bereit. Diese Story beginnt Teil 1 auch dann und beendet Schritte bei Unterbrechungen sauber.

**ADR Governing Implementation**: ADR-0007 §2 (Einstieg liest nur Lesesichten und hält nie `KommandoPort`), §7 (zentrale `EingabeSperre`)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1 Nach dem Laden (GDD AC-15, EI-UX-AC-17).** Mit einem gültigen Stand und `teil1_fertig` false läuft nach langer Abwesenheit zuerst der Lauf und die Folge, danach beginnt Teil 1 bei Schritt 1.
- [x] **AC-2 Rückkehr (GDD AC-16).** Beginnt in Schritt 3 nach dem Verstecken ein Lauf, endet der Schritt, die Werte bleiben false, und beim nächsten Eintritt in Ruhe beginnt Schritt 1. Ohne Lauf steht Schritt 3 weiter.
- [x] **AC-3 Uhr und anderer Tab (GDD AC-20, EI-UX-AC-26).** Kommt in einem Schritt die Uhr-Rückfrage oder die Sperre „woanders geöffnet“, endet der Schritt. Nur Rückfrage oder Sperre steht, beide Werte sind unverändert.
- [x] **AC-4 Nachweis zuerst (GDD Regel 9).** Steht beim Beginn ein Nachweis in Bereit oder im Schließen, beginnt Teil 1 erst nach dem Schließen.

---

## Implementation Notes

- Eine gemeinsame Startprüfung für Gründung und Laden: `teil1_fertig` false, Kern Live, Karte steht, Entscheidungs-Oberfläche in Ruhe, kein Lauf.

---

## Out of Scope

- Ohne Speicher (Story 016)

---

## Files

- `src/host/host_teil1.gd`, `src/anzeige/einstieg/einstieg_teil1.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_teil1_unterbrechung_test.gd` — must exist and pass

**Status**: belegt. `tests/integration/host/host_teil1_test.gd` (Fälle `test_015_*`) und `tests/unit/einstieg/einstieg_teil1_zustand_test.gd`, grün; Neuladen im Browser: `production/qa/evidence/einstieg-014-evidence.md`.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-014-teil-1-im-host.md`
