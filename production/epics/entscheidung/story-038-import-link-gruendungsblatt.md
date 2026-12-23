# Story 038: Link „Spielstand importieren“ auf dem Gründungsblatt

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/einstieg.md` (Edge Case Umzug, AC-14), `design/gdd/reederei-identitaet.md` (Regel 2), `design/gdd/spielstand.md` (Regel 16)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-4, EI-UX-AC-18), `design/ux/spielstand.md` (UR15, SP-13)
**ADR Governing Implementation**: ADR-0002 §19, ADR-0009 §13. Keine ADR-Änderung.

**Engine**: Godot 4.7.2 | **Risk**: LOW

Das Gründungsblatt hielt nur den Platz frei. Wer seinen Stand aus dem Tab in die App holen wollte, musste zuerst eine Reederei gründen und sie dann ersetzen.

---

## Acceptance Criteria

- [x] Bei leerem Speicher steht unter „Reederei gründen“ der Link, 44 dp hoch; mit „Abbrechen“ (neue Welt über einer alten, Laden gescheitert) fehlt er.
- [x] Ein Tipp öffnet das Import-Sheet. Abbrechen bringt das Blatt mit den Eingaben zurück.
- [x] Ein gültiger Stand wird bei leerem Speicher ohne Rückfrage geschrieben, das Spiel lädt neu und zeigt die Karte.
- [x] Ein beschädigter Stand nennt den Grund und schreibt nichts.
- [x] Ohne Speicher steht der Link mit 40 % und dem Grund „In diesem Fenster wird nichts gesichert.“ und öffnet nichts.

---

## Out of Scope

- Import nach „Laden gescheitert“ (EI-UX-OQ-16 offen).
- `Verteilung.Wahl.import_link` gilt nur für L2. Der Link richtet sich nach dem Fall des Blatts, weil er laut GDD auch im Tab steht.

---

## Test Evidence

**Required evidence**: Bild in `production/qa/evidence/`; `tests/integration/host/host_spielstand_anschluss_test.gd`, `tests/integration/identitaet/gruendungsblatt_szene_test.gd`.

**Status**: [x] Vorhanden, 2026-12-23. Bilder aus dem Web-Bau „Spieler“: `eo-import-link-390-2026-12-23.png`, `eo-import-link-320-2026-12-23.png`, `eo-import-link-sheet-390-2026-12-23.png`. Wiederholbar mit `node tools/web/tipplauf/lauf.cjs <Bau> --teil umzug`. Nicht am Telefon geprüft.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-032-spielstand-sheets.md`, `production/epics/identitaet/story-010-gruendungsblatt-an-host-und-einstieg.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-23
**Criteria**: 5/5 erfüllt
**Deviations**: None. Am iPhone nicht gemessen.
**Test Evidence**: `tests/integration/host/host_spielstand_anschluss_test.gd` (20 Fälle) und `tests/integration/identitaet/gruendungsblatt_szene_test.gd` (10), am 2026-12-23 grün; Bilder `production/qa/evidence/eo-import-link-*-2026-12-23.png`
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
