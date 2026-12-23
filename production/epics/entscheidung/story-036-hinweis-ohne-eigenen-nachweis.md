# Story 036: Hinweis „Ohne eigenen Nachweis“

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (angelegt und umgesetzt)

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regel 4, AC-9)
**UX**: `design/ux/brennpunkt.md` (K5, BP-8), `design/ux/kontor.md` (Grundsätze, „Grenze erreicht“)
**ADR Governing Implementation**: ADR-0007 §1. Keine ADR-Änderung.

**Engine**: Godot 4.7.2 | **Risk**: LOW

Der Text `bm_ohne_nachweis` und das Flag in `BrennpunkteBearbeitet` standen bereit, aber keine Oberfläche zeigte sie.

---

## Acceptance Criteria

- [x] Hat das laufende Fenster `eingriffe_nachweis_max` Maßnahmen, steht der Satz mit Umriss-Zeichen im Kopf von Brennpunkt-Sheet und Grundsätze-Blatt.
- [x] Darunter fehlt er; Investitionen zählen nicht.
- [x] Er sperrt nichts: Felder und Primärknopf bleiben bedienbar.

---

## Out of Scope

- Der Text kennt nur die Mehrzahl.
- Verdrängter Nachweis bei der nächsten Maßnahme (UX `panels.md` PN-15).

---

## Test Evidence

**Required evidence**: Bild in `production/qa/evidence/`; `tests/integration/entscheidungs_oberflaeche/brennpunkt_sheet_eingehaengt_test.gd`.

**Status**: [x] Vorhanden, 2026-12-23. Bilder aus dem Web-Bau „Spieler“: `eo-ohne-nachweis-390-2026-12-23.png`. Wiederholbar mit `node tools/web/tipplauf/lauf.cjs <Bau> --teil takt`. Seit `2f2cedc6` steht der Satz auf 390 × 844 vor der Annahme ganz ohne Rollen im Bild; nach der Annahme kommt „Gilt ab der nächsten Zuweisung.“ dazu, dann ist seine erste Zeile sichtbar (Bild). Auf kleinen Bildschirmen kann der Hinweis aus dem Bild gescrollt sein; die UX-Spec legt dafür keinen Sprung fest. Nicht am Telefon geprüft. Brennpunkt-Sheet: `eo-ohne-nachweis-brennpunkt-390-2026-12-23.png` (Testszene).

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-005-pruefen-waehlen-senden-warten.md`
- Unlocks: None
