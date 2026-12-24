# Story 026: Zielkarte und Zielzeile

> **Epic**: Einstieg
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (erstes Ziel „Dichterer Takt“ eingearbeitet)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 16; AC-36)
**UX**: `design/ux/einstieg.md` (Wireframes 9 und 10, Texte der Ziele; EI-UX-AC-36, -37, -38, -40)
**Requirement**: `TR-einstieg-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die beiden Formen der Zielanzeige als Baustein: Karte mit Segmenten, Text, Balken und Knöpfen, und die eingeklappte Zeile. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-24)
ADR-0009: Web-Plattform-Bündel. Textgröße bis 200 % und „Bewegung reduzieren“ kommen über die Plattform-Schicht (§11). (Version 2026-12-14)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1 Texte (EI-UX-AC-36, -37).** Jede Zeile der Tabelle „Texte der Ziele“ erscheint wörtlich mit ihren Knöpfen, der Balken nur bei Z3; kein Text hat mehr als drei Sätze, und auf 320 × 568 bei 100 % keiner mehr als fünf Zeilen.
- [x] **AC-2 Lage (EI-UX-AC-38).** Karte und Zeile enden bei 730, 587 und 488 dp und nehmen nur auf ihrer eigenen Fläche Tipps an.
- [x] **AC-3 Ein- und ausklappen (GDD AC-36).** „Später“ und „Zur Karte“ führen zur Zielzeile, ein Tipp auf die Zeile zur Karte; mit reduzierter Bewegung ohne Übergang.
- [x] **AC-4 Ohne Farbe (EI-UX-AC-40).** In Graustufen sind gefüllte und offene Segmente zu unterscheiden.

---

## Implementation Notes

- Muster L8 bis L11 in `design/ux/interaction-patterns.md`. Der Baustein bekommt Ziel, Stufe und Werte von 025 und liest selbst keine Lesesicht; der Test speist ihn mit festen Werten.
- Taktstufen, Preise und Zeiten sind Platzhalter, nie fester Text.
- Aufbau und Knopfstil der Textkarte wiederverwenden (`textkarte.gd`), aber ohne Eingabesperre.

---

## Out of Scope

- Wann sie erscheint und was die Knöpfe öffnen (034)

---

## Files

- `src/anzeige/einstieg/zielkarte.gd`, `src/anzeige/einstieg/zielzeile.gd`, `src/anzeige/einstieg/zielkarte_werte.gd` (Texte und Maße prüfen), `assets/data/darstellung/einstieg_texte.json` (Objekt `ziele`)
- `tests/unit/einstieg/zielkarte_test.gd`; Belegszene `tests/web/ziele_szene.gd`, `tests/web/testgeruest_web.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `tests/unit/einstieg/zielkarte_test.gd`
- `production/qa/evidence/ei-ziel-1.png` bis `ei-ziel-3.png`, `ei-ziel-klein.png`, `ei-zielzeile.png`, `ei-ohne-speicher-ziel.png`

**Status**: [x] Created, green (2026-12-24); 17 Fälle. Bilder aus einer Testszene, siehe `production/qa/evidence/einstieg-026-evidence.md`; Bilder aus dem Spiel erst mit Story 034

---

## Dependencies

- Depends on: `production/epics/einstieg/story-025-zielauswahl-und-fortschritt.md`
- Unlocks: `production/epics/einstieg/story-034-ziele-im-spiel.md`
