# Story 013: Textkarte der Führung

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 5; UI Requirements; AC-6)
**UX**: `design/ux/einstieg.md` (Component Inventory „Textkarte“, Layout Zones; EI-UX-AC-5, -8, -14)
**Requirement**: `TR-einstieg-010`; für die Textkarte selbst gibt es keine TR-ID (Lücke, siehe EPIC.md)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Textkarte trägt Titel, Zähler, Text und Knöpfe eines Schritts. Sie liegt über der Leiste im Daumenbereich.

**ADR Governing Implementation**: ADR-0007 §2 (Einstieg liest nur Lesesichten und hält nie `KommandoPort`), §7 (zentrale `EingabeSperre`); ADR-0009 §11 (Textgröße)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1 Lage (EI-UX-AC-5, GDD AC-6).** Auf 390 × 844, 375 × 667 und 375 × 568 endet die Karte bei 730 / 587 / 488 dp, ist B − 32 dp breit, und die Knöpfe liegen bei 666–714 / 523–571 / 424–472 dp, also unter `daumen_oben`.
- [x] **AC-2 Inhalt (EI-UX-AC-8).** Titel, Zähler „n / N“ und Text stehen in Petrol auf Knochenweiß. „Überspringen“ steht links, „Weiter ›“ oder das Schlusswort rechts als Pille. Jeder Knopf ist mindestens 48 dp hoch.
- [x] **AC-3 Höhe.** Die Karte wächst mit den Zeilen nach oben (116 dp + Zeilen × 19,5 dp). Ab der siebten Zeile scrollt der Text, die Knöpfe bleiben stehen.
- [x] **AC-4 Kein Selbstlauf (EI-UX-AC-14).** Ohne Tipp steht ein Schritt nach 10 min unverändert.

---

## Implementation Notes

- Maße und Farben aus `textkarte.json`, geprüft wie `MeldebildschirmWerte`.
- Die Oberkante der Leiste kommt vom Anschluss, nicht aus einer Zahl im Code.

---

## Out of Scope

- Einblenden und Wechsel mit Bewegung, Textgröße bis 200 %, Querformat (Story 017)
- Lage über einem offenen Sheet (Story 019)

---

## Files

- `src/anzeige/einstieg/textkarte.gd`, `src/anzeige/einstieg/textkarte.tscn` (neu)

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `tests/unit/einstieg/textkarte_test.gd`
- `production/qa/evidence/ei-schritt-1.png` bis `ei-schritt-6.png`, dazu ein Bild auf 320 × 568

**Status**: belegt. `tests/unit/einstieg/textkarte_test.gd`, grün; Bilder `ei-schritt-1.png` bis `ei-schritt-6.png`, `ei-schritt-4-klein.png`, Protokoll `production/qa/evidence/einstieg-014-evidence.md`.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-012-teil-1-ablauf.md`
- Unlocks: Story 014
