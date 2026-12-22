# Story 016: Teil 1 ohne Speicher

> **Epic**: Einstieg
> **Status**: Blocked
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S (halber Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 4 und 7; States „Ohne Speicher“; Edge Case „IndexedDB fehlt“)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-7, -18, -29; EI-UX-OQ-13)
**Requirement**: `TR-einstieg-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**Blockiert:** Die UX-Spec beginnt Teil 1 ohne Speicher, sobald der Kern Live und das Blatt abgeglitten ist. GDD Regel 4 verlangt die Bestätigung beider Plätze, und die Zustandstabelle führt aus „Ohne Speicher“ nur zu „Laden“. Der Nachzug im GDD (EI-UX-OQ-13) braucht die Entscheidung des Nutzers.

**ADR Governing Implementation**: ADR-0002 §17 (L10, kein Schreiben bis zum Neuladen); ADR-0007 §2 (Einstieg liest nur Lesesichten und hält nie `KommandoPort`), §7 (zentrale `EingabeSperre`)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Beginn (EI-UX-AC-29).** Nach L10 und der Gründung beginnt Teil 1, sobald der Kern Live und das Blatt abgeglitten ist, ohne Platzbestätigung.
- [ ] **AC-2 Fünf Schritte (EI-UX-AC-7, -18).** In App und Tab zählt die Anzeige bis „5 / 5“, Schritt 5 trägt „Los geht’s“, und das Band „Speichern nicht möglich“ wird nie hervorgehoben.
- [ ] **AC-3 Ende.** Nach Teil 1 gilt wieder der Zustand „Ohne Speicher“; das Gründungsblatt bleibt bis zum Neuladen gesperrt.

---

## Implementation Notes

- Erst nach der Entscheidung umsetzen. Gilt das GDD in der heutigen Fassung, entfällt die Story, und die UX-Spec ist zu ändern.

---

## Out of Scope

- Gesperrter Import-Link auf dem Blatt (kein Besitzer im Epic, siehe EPIC.md)

---

## Files

- `src/anzeige/einstieg/einstieg.gd`, `src/host/host_teil1.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_teil1_ohne_speicher_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-014-teil-1-im-host.md`; Nutzerentscheidung zu EI-UX-OQ-13
