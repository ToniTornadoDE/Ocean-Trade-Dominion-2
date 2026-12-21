# Story 026: Antwortzeiten am Gerät

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Game Feel; AC-40); übernommen aus `design/gdd/fracht-und-nachfrage.md` AC-68 und die ausgelagerten Tippantwort-TRs der Core-Epics
**Requirement**: `TR-oberflaeche-010`; übernommen `TR-fracht-011`, `TR-wirtschaft-010`, `TR-engpass-010`, `TR-liniennetz-012`, `TR-schiffe-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Messungen im Web-Build auf dem iPhone 18 Pro (Safari-Tab und Home-Screen-App): Sheet beginnt höchstens 33 ms nach dem Kartentreffer; Panels erscheinen höchstens 100 ms nach dem Tipp; jede Wahl ist im nächsten Bild sichtbar.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5, §7); ADR-0008: Test- und Messinfrastruktur (§7 Messliste)
**ADR Decision Summary**: Antwortbudgets der Darstellung; Messungen am Gerät nach der Messliste, Werte als JSON in `production/qa/evidence/`.
**ADR Version**: ADR-0007 2026-12-11; ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messung vom Touch-Ereignis bis zum ersten Frame mit sichtbarem Ergebnis; Messbau statt Spieler-Preset.

**Control Manifest Rules (this layer)**:
- Required: Messungen im Messbau nach ADR-0008.
- Forbidden: Messcode im Spieler-Preset wirksam.
- Guardrail: Sheet ≤ 33 ms nach Treffer; Panel ≤ 100 ms nach Tipp; Wahl ≤ 16 ms.

---

## Acceptance Criteria

- [ ] **AC-40** **GIVEN** `BM_R`, **WHEN** 20 Mal ein Kartentreffer gemeldet wird, **THEN** beginnt das Sheet jedes Mal im selben oder nächsten Bild zu öffnen (höchstens 33 ms nach der Meldung).
- [ ] **Fracht AC-68** (UI) **GIVEN** das Spiel im Web-Build auf dem iPhone 18 Pro, **WHEN** 20 Mal ein Hafen und 20 Mal eine Linie angetippt wird, **THEN** erscheint das Hafen-Panel beziehungsweise der Linienfilter in jedem Fall höchstens 100 ms nach dem Tipp (gemessen vom Touch-Ereignis bis zum ersten Frame mit sichtbarem Panel); die Messwerte liegen in `production/qa/evidence/fn-antwortzeit.json`.
- [ ] **Tippantwort der Core-TRs** **GIVEN** Kredit-Sheet, Grundsätze-Blatt und Linien-Panel im Web-Build auf dem iPhone 18 Pro, **WHEN** je 20 Mal eine Wahl getippt wird, **THEN** ändert sich die Anzeige jedes Mal höchstens 100 ms nach dem Tipp, ohne Kommando an den Kern (TR-wirtschaft-010, TR-engpass-010, TR-liniennetz-012, TR-schiffe-012); Werte in `production/qa/evidence/eo-tippantwort.json`.

---

## Implementation Notes

- Das dritte Kriterium fasst die ausgelagerten Tippantwort-TRs als prüfbaren Fall; Engpass AC-39 (Grundsätze-Blatt) ist in Story 015 und kann im selben Lauf gemessen werden.
- Ergebnis zu GDD OQ-10 (Journal unter Last) hier nicht abnehmen; Prüfpunkt A.

---

## Out of Scope

- Epic Karte: Bildrate und Treffer im selben Bild (karte/story-023)

---

## Files

- `production/qa/evidence/eo-sheet-antwortzeit.json`, `fn-antwortzeit.json`, `eo-tippantwort.json` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: Messprotokolle oben in `production/qa/evidence/` (dokumentierte Gerätemessung).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-008-brennpunktliste-und-sonderlagen.md`, `production/epics/entscheidung/story-013-kredit-ablehnung-sicherung-stichtag.md`, `production/epics/entscheidung/story-015-grundsaetze-blatt.md`, `production/epics/entscheidung/story-016-hafen-panel.md`, `production/epics/entscheidung/story-017-linien-panel.md`; Web-Belege (anderes Epic): `production/epics/web-plattform/story-005-safe-area.md`, `production/epics/web-plattform/story-009-querformat.md` (bis dahin headless gegen `FestePlattform`)
- Unlocks: None
