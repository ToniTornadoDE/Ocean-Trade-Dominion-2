# Story 020: Einstieg wiederholen

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S (halber Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 13; AC-13)
**UX**: `design/ux/einstieg.md` (Entry & Exit Points)
**Requirement**: `TR-einstieg-007`, `TR-einstieg-008`; für die Schrittfolge selbst gibt es keine TR-ID (Lücke, siehe EPIC.md)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kontor-Eintrag „Einstieg wiederholen“ meldet `Oberflaeche.einstieg_wiederholen_gewuenscht`. Heute hört niemand zu.

**ADR Governing Implementation**: ADR-0007 §2 (Einstieg liest nur Lesesichten und hält nie `KommandoPort`), §7 (zentrale `EingabeSperre`)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1 Neu beginnen (GDD AC-13).** Ein Tipp schließt den Stapel, und Teil 1 beginnt bei Schritt 1, aus der Nahsicht nach dem Ruf „Welt“.
- [x] **AC-2 Teil 2 (GDD AC-13).** Danach folgt Teil 2 genau dann, wenn ein passender Brennpunkt besteht, auch bei `teil2_fertig` true.
- [x] **AC-3 Werte.** `teil1_fertig` und `teil2_fertig` bleiben unverändert, auch nach „Überspringen“.

---

## Implementation Notes

- Regel 8 setzt `teil1_fertig` am Ende von Teil 1. Beim Wiederholen darf der Wert nach Regel 13 nicht wechseln, auch nicht von false auf true.

---

## Out of Scope

- Aussehen des Kontor-Eintrags (Entscheidungs-Oberfläche)

---

## Files

- `src/host/host_teil1.gd`, `src/host/host_teil2.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_einstieg_wiederholen_test.gd` — must exist and pass

**Status**: belegt. `tests/integration/host/host_teil2_test.gd` (Fall `test_020_*`) und `tests/unit/einstieg/einstieg_teil2_test.gd`, grün; Browserlauf bei 130 und 200 %: `production/qa/evidence/einstieg-014-evidence.md`.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-014-teil-1-im-host.md`; AC-2 zusätzlich `production/epics/einstieg/story-019-teil-2-prognose.md`
