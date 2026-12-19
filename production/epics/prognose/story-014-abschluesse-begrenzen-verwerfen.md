# Story 014: Abschlüsse begrenzen und verwerfen

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 10 und 12; Zustand „Abgelegt unvollständig“; AC-50 Laufzeitteil, AC-28 Teil Abschlüsse)
**Requirement**: `TR-prognose-006`, `TR-prognose-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Höchstens `abschluesse_max` Abschlüsse laufen zugleich; kommt ein weiterer hinzu, endet der älteste als „Abgelegt unvollständig“. Bei Pausiert und beim Rückfall von Live nach Nachholen enden alle laufenden Abschlüsse ebenso; sie werden nie fortgesetzt.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2 „Verwerfen“, §4)
**ADR Decision Summary**: Wechselt der Kern nach Pausiert oder wegen Rückstand nach Nachholen, verwirft er Lauf und Abschlüsse; Abschlüsse enden in der Ablage als „Abgelegt unvollständig“. Zugleich höchstens 4 Lauf-Forks und 6 Abschluss-Forks.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine Engine-API über GDScript hinaus.

**Control Manifest Rules (Feature)**:
- Required: Bei Pausiert oder Rückfall nach Nachholen werden Lauf und Abschlüsse verworfen („Abgelegt unvollständig“).
- Forbidden: Prognose-Abschlüsse werden nicht gespeichert und nach dem Laden fortgesetzt.

---

## Acceptance Criteria

- [ ] **AC-1 Überlauf (GDD AC-50, Laufzeitteil).** Mit `abschluesse_max` = 3 und laufenden Abschlüssen 5, 7 und 9 endet bei Annahme von Eingriff 11 mit eigenem Nachweis Abschluss 5 als „Abgelegt unvollständig“, und es laufen genau 7, 9 und 11.
- [ ] **AC-2 Pausiert (GDD AC-28).** Geht der Kern auf Pausiert, sind alle Forks verworfen, auch die der Abschlüsse; jeder laufende Abschluss endet als „Abgelegt unvollständig“ und behält die Messpunkte bis dahin.
- [ ] **AC-3 Rückfall (GDD AC-28).** Fällt der Kern wegen Rückstand von Live nach Nachholen zurück, endet jeder laufende Abschluss als „Abgelegt unvollständig“ und wird beim Wechsel auf Live nicht fortgesetzt.

---

## Implementation Notes

- `abschluesse_max` kommt aus Klasse B (Story 002); der Test nutzt `P0`.
- Die Meldung „Strichelung entfällt“ an die Karte baut Story 017; hier genügt der Zustand des Eintrags.

---

## Out of Scope

- Story 017: Meldung an den `Karte-Double` (GDD AC-48)
- Story 016: Vermerk „unvollständig“ nach Sichern und Laden (GDD AC-38)

---

## Files

- `src/systeme/prognose/prognose_abschluss.gd`, `src/systeme/prognose/prognose.gd`
- `tests/unit/prognose/prognose_abschluesse_verwerfen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_abschluesse_verwerfen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-013-abschluss-beim-bestaetigen.md`
- Unlocks: `production/epics/prognose/story-017-stehende-strichelung.md`, `production/epics/prognose/story-021-messung-pruefpunkt-a.md`
