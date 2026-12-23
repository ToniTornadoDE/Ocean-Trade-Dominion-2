# Story 035: Sichtbares „‹ Zurück“ auf Ebene 2

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (angelegt und umgesetzt)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 5)
**UX**: `design/ux/interaction-patterns.md` (R2), `design/ux/kontor.md`, `design/ux/panels.md`, `design/ux/spielstand.md`
**ADR Governing Implementation**: ADR-0007 §1. Keine ADR-Änderung.

**Engine**: Godot 4.7.2 | **Risk**: LOW

Von Ebene 2 kam der Spieler nur mit Griff, Kartentipp oder Escape zurück. Einen sichtbaren Knopf hatten nur die Spielstand-Sheets.

---

## Acceptance Criteria

- [x] Jedes Sheet auf Ebene 2 trägt links in der Titelzeile „‹ Zurück“, mindestens 44 × 44 dp; auf Ebene 1 fehlt es.
- [x] Ein Tipp führt zur Ebene darunter; nichts wird gesendet.
- [x] Der Titel des Sheets steht rechts daneben und nur einmal. Investieren, Darstellung und Spielstand, die keine Titelzeile hatten, bekommen sie auf Ebene 2.
- [x] Jedes Blatt bleibt mit der Zeile im Bild und jeder Knopf erreichbar, auch auf 320 × 568.

---

## Out of Scope

- Das Logbuch ersetzt den Stapel (GDD, Kontor) und ist keine Ebene 2.
- Export, Import, Text, Vergleich und Neue Welt behalten ihren eigenen Kopf (Story 032).
- Das Brennpunkt-Sheet hat auf Ebene 1 weiterhin keine Titelzeile.

---

## Test Evidence

**Required evidence**: Bild in `production/qa/evidence/`; `tests/integration/entscheidungs_oberflaeche/kontor_eingehaengt_test.gd`, `sheet_scrollen_test.gd`.

**Status**: [x] Erstellt 2026-12-23. Ohne die Zeile schlagen beide neuen Fälle fehl. Bilder aus dem Web-Bau (Tipplauf `bogen`): `eo-zurueck-investieren-390-2026-12-23.png`, `eo-zurueck-investieren-320-2026-12-23.png`, `eo-zurueck-abrechnung-390-2026-12-23.png`. Nicht am Telefon geprüft. Darstellung, Spielstand, Kredit und Tilgen: siehe Protokoll `production/qa/evidence/eo-belege-2026-12-23.md`.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`
- Unlocks: None
