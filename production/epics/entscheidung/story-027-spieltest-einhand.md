# Story 027: Spieltest Einhand-Bedienung

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Game Feel; Open Questions OQ-4, OQ-5; AC-41)
**Requirement**: `TR-oberflaeche-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Advisory-Spieltest mit fünf Testenden ohne Erklärung. Er beantwortet zugleich OQ-4 (reichen 3 Maßnahmen je Screen) und OQ-5 (Daumen im unteren Drittel auf großen Geräten).

**ADR Governing Implementation**: N/A — Spieltest ohne Code; die Umsetzung, die er prüft, regeln die Stories 001 bis 025.
**ADR Decision Summary**: N/A
**ADR Version**: N/A

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Build auf dem iPhone 18 Pro, Safari-Tab und Home-Screen-App.

**Control Manifest Rules (this layer)**:
- Required: Beleg in `production/qa/evidence/`.
- Forbidden: Hilfe oder Erklärung während des Tests.
- Guardrail: mindestens 4 von 5 ohne Hilfe.

---

## Acceptance Criteria

- [ ] **AC-41** (Advisory, Spieltest) **GIVEN** 5 Testende ohne Erklärung, **WHEN** sie den Auftrag „Gib am Engpass in Rotterdam eine Maßnahme und kaufe danach einen Kai“ mit einer Hand ausführen, **THEN** schaffen es mindestens 4 ohne Hilfe und ohne die zweite Hand; die Zeiten stehen im Beleg `eo-einhand.md`.

---

## Implementation Notes

- Vorlage `/playtest-report`; Gerät, Griff und Zeiten je Person notieren, keine personenbezogenen Daten im Repo (Kürzel P1 bis P5).
- Beobachtungen zu OQ-4 und OQ-5 im Beleg festhalten und an `game-designer` und `ux-designer` geben.

---

## Out of Scope

- Story 026: Messungen der Antwortzeiten

---

## Files

- `production/qa/evidence/eo-einhand.md` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: dokumentierter Spieltest `production/qa/evidence/eo-einhand.md` (Advisory).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-011-hafenwahl-linie-anlegen-schiffskauf.md`, `production/epics/entscheidung/story-022-sheet-mit-echter-karte.md`, `production/epics/entscheidung/story-025-beleg-brennpunkte-und-prognose.md`
- Unlocks: None
