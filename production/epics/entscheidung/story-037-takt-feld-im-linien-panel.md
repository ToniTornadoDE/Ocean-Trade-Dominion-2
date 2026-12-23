# Story 037: Takt-Feld im Linien-Panel

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (angelegt und umgesetzt)

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (AC-69, AC-72), `design/gdd/entscheidungs-oberflaeche.md`
**UX**: `design/ux/panels.md` (PN-5, PN-7, PN-8), Mockup `design/ux/mockups/panels-block3.png`
**ADR Governing Implementation**: ADR-0007 §1. Keine ADR-Änderung.

**Engine**: Godot 4.7.2 | **Risk**: LOW

Das Kommando `takt_setzen` war fertig, aber der Spieler konnte den Takt nur über einen Brennpunkt ändern.

---

## Acceptance Criteria

- [x] Das Linien-Panel zeigt vier Stufen mit Abstand in Stunden, Ringen und Schiffsbedarf der Hafenfolge.
- [x] Die geltende Stufe trägt „gilt“ und ist nicht wählbar.
- [x] Wählen sendet nichts und zeigt die Prognose; ein zweiter Tipp hebt die Wahl auf.
- [x] Takt und Schiffszahl teilen sich eine Wahl: Die neue verwirft die alte.
- [x] „Takt setzen“ sendet genau ein Kommando; danach steht „Maßnahme gesetzt“ und die neue Stufe gilt.
- [x] Alles bleibt auf 320 × 568 erreichbar.

---

## Out of Scope

- Takt im Brennpunkt-Sheet.

---

## Test Evidence

**Required evidence**: Bild in `production/qa/evidence/`; `tests/unit/entscheidungs_oberflaeche/linien_panel_test.gd`, `tests/integration/host/host_oberflaeche_leser_test.gd`.

**Status**: [x] Vorhanden, 2026-12-23. Bilder aus dem Web-Bau „Spieler“: `eo-takt-gewaehlt-390-2026-12-23.png`, `eo-takt-gewaehlt-320-2026-12-23.png`, `eo-takt-gesetzt-390-2026-12-23.png`. Wiederholbar mit `node tools/web/tipplauf/lauf.cjs <Bau> --teil takt`. Nicht am Telefon geprüft. Bilder am Abend des 2026-12-23 mit dem heutigen Aufbau neu aufgenommen.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-017-linien-panel.md`
- Unlocks: None
