# Story 012: Kredit- und Tilgen-Sheet mit Stufen-Chips, keine Tastatur

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 13; AC-18); übernommen aus `design/gdd/wirtschaft-und-abrechnung.md` AC-49, AC-50 (UI-Kriterien, Epic Wirtschaft)
**Requirement**: `TR-oberflaeche-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Beträge wählt der Spieler nur über vier Stufen-Chips. Kredit- und Tilgen-Sheet zeigen Rahmen beziehungsweise Schuld und einen Primärknopf ohne „Bestätigen“ und „Abbrechen“. Eine Tastatur erscheint nur bei „Import als Text“ und im Namensfeld des Gründungsblatts.

**ADR Governing Implementation**: ADR-0009: Web-Plattform-Bündel (§9); ADR-0007: Darstellung (§2)
**ADR Decision Summary**: `html/experimental_virtual_keyboard=false` bleibt; eine Tastatur erscheint nur für zwei Felder. Kommandos über `KommandoPort` nach Prüfung.
**ADR Version**: ADR-0009 2026-12-14; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Tastatur-Verhalten nur im Web-Build auf iOS prüfbar.

**Control Manifest Rules (this layer)**:
- Required: Stufen und Beträge aus der Lesesicht von Wirtschaft; Stufenrundung nach deren UI Requirements.
- Forbidden: Textfeld für Beträge.
- Guardrail: Chips ≥ 44 × 44 dp unter `daumen_oben`.

---

## Acceptance Criteria

- [ ] **AC-18** (Regel 13) **GIVEN** Kredit- und Tilgen-Sheet, **WHEN** sie geöffnet werden, **THEN** gibt es genau vier Stufen-Chips und kein Textfeld; kein Bildschirm außer „Import als Text“ und dem Gründungsblatt öffnet die Tastatur. Dort stehen Textfeld und Knopfzeile direkt über der Oberkante der Tastatur, und auf `EO_KLEIN` bleibt die Titelzeile sichtbar (SP5).
- [ ] **Wirtschaft AC-49** (UI) **GIVEN** 1 K, `kasse` 10 000 000, `schuld` 0 und freien Rahmen 3 600 000, **WHEN** das Kredit-Sheet öffnet, **THEN** zeigt es den freien Rahmen 36 000, bietet die Stufen 9 000, 18 000, 27 000 und 36 000 als Chips ohne Tastatur, zeigt Zins je Abrechnung, Deckel und Tilgungsregel sowie einen Primärknopf „Kredit aufnehmen“, ohne „Bestätigen“ und „Abbrechen“ (KO4); Wahl der Stufe 18 000 und Tipp auf „Kredit aufnehmen“ senden `kredit_aufnehmen(1 800 000)`.
- [ ] **Wirtschaft AC-50** (UI) **GIVEN** `schuld` 3 600 000 und `kasse` 2 000 000, **WHEN** das Tilgen-Sheet öffnet, **THEN** zeigt es die offene Schuld 36 000, bietet die Stufen 5 000, 10 000, 15 000 und 20 000, also 25 bis 100 % von min(Schuld, Kasse), und zeigt einen Primärknopf „Tilgen“, ohne „Bestätigen“ und „Abbrechen“ (KO4).

---

## Implementation Notes

- Stufen und Anzeige-Beträge liefert die Lesesicht von Wirtschaft (Geld in Hundertsteln, Anzeige ohne Nachkommastellen).
- Prüfung und Senden über `KommandoWeg` (Story 005); kein Bestätigungsstreifen.
- Der Tastatur-Teil von AC-18 („Import als Text“) gehört dem Menü Spielstand; hier nur der Nachweis, dass Kredit und Tilgen keine öffnen.

---

## Out of Scope

- Story 013: Ablehnungen, verzögerte Sicherung, Stichtag im Besuch
- Story 009: Kredit-Sheet ohne freien Rahmen (AC-45, KZ2)

---

## Files

- `src/anzeige/oberflaeche/kredit_sheet.gd` (neu), `src/anzeige/oberflaeche/stufen_chips.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/kredit_tilgen_sheet_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Screenshots `eo-kredit.png` und `eo-tilgen.png` in `production/qa/evidence/` (Web-Build, Playwright); dazu der Unit-Test oben für Stufen und Kommando.

**Status**: [x] Vorhanden, 2026-12-23: `eo-kredit.png`, `eo-tilgen.png` aus dem Spiel. Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-005-pruefen-waehlen-senden-warten.md`, `production/epics/entscheidung/story-009-bestaetigungsstreifen-und-folgen.md`
- Unlocks: `production/epics/entscheidung/story-013-kredit-ablehnung-sicherung-stichtag.md`


## Stand 2026-12-21 (vor `/story-done`)
- Umgesetzt: `src/anzeige/oberflaeche/stufen_chips.gd`, `kredit_sheet.gd`, `assets/data/darstellung/kredit_sheet.json`, `tests/unit/entscheidungs_oberflaeche/kredit_tilgen_sheet_test.gd` (13 Tests grün); EO-Gesamtlauf 262 grün.
- **Offen, blockiert:** Screenshots `eo-kredit.png`, `eo-tilgen.png` (Rendern hängt, siehe Story 016).
- Offen: Einhängen der Arten `KREDIT`/`TILGEN` in `oberflaeche.gd`; Wortlaute brauchen Freigabe ux-designer; Stufen rechnet die Oberfläche selbst (besser: Lesesicht-Funktion im Epic Wirtschaft).
- Eigene Entscheidungen: freier Rahmen `max(0, rahmen − schuld)`; jede Stufe ein Kandidat des `KommandoWeg` (gesperrter Chip = abgelehntes Feld, deckt KZ2); Maße aus `darstellung.json`, `chip_luecke` 8; Stufen-Feld als ein Sheet-Feld.


## Wortlaut-Prüfung 2026-12-21
- kredit_sheet.json: Titel, Zins-Satz, Knöpfe GDD-fest; `rahmen`, `schuld`, `tilgung`, `betrag` vorläufig; `deckel` nachgeschärft; Lesezeile „Stufen: …“ (kontor.md:177) ergänzt. Vorläufige Wortlaute sind Vorschläge, bis GDD oder UX sie festlegen (Prüfung durch writer-Subagent, kein Widerspruch zum GDD).
