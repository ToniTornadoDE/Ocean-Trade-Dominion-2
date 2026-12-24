# Story 038: Dunkle Kontur um alle Kartentexte

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 24); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar an jedem Hafennamen und jeder Zahl: ein schmaler dunkler Saum wie im Entwurf. Er ist die Voraussetzung für helle Wolken und Brandung.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Render-on-Demand)
**ADR Decision Summary**: `queue_redraw()` nur in den Fällen von §5; die Karte meldet ein Bild im Bild davor mit `Host.zeichnen_angekuendigt(true)`.
**ADR Version**: 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeichnen auf eigenen CanvasItems; Verhalten im Web-Export nach dem Wissensstand des Modells nicht sicher bekannt.

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach ADR-0007 §5; reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Kommandos senden oder den Kern direkt lesen; ein Bild erzwingen, um den Kern rechnen zu lassen.

---

## Acceptance Criteria

- [x] **AC-62** (Regel 24, Kontur) **GIVEN** jeder Text der Karte, **WHEN** er über Meer, Land, Brandung mit 34 % und Wolke mit 12 % liegt, **THEN** hat er gegen seine Kontur mindestens 4,5:1; Platzwahl und Zeichenliste-Rechtecke sind mit und ohne Kontur gleich.
- [x] **Größe und Lage**: Schriftgröße, Lage und Abstände aller Texte sind mit und ohne Kontur gleich.

---

## Implementation Notes

- Heute zeichnet die Karte Texte ohne Kontur (`_form_zeichnen`, `FORM_TEXT`).
- Kontur vor dem Text zeichnen, etwa mit `draw_string_outline`; API gegen `docs/engine-reference/godot/` prüfen.
- Unter einer Abdeckung wird die Kontur mit demselben Anteil gemischt wie der Text.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Text in Leiste, Sheets und Panels

---

## Files

- `src/anzeige/karte/karte.gd`, `src/anzeige/karte/karte_werte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_textkontur_test.gd` (neu)
- `production/qa/evidence/kn-kontur.png` (neu)
- `production/qa/evidence/karte-038-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_textkontur_test.gd` besteht; `production/qa/evidence/kn-kontur.png` + Sign-off in `production/qa/evidence/karte-038-evidence.md`.

**Status**: [~] In Review: `tests/unit/karte/karte_textkontur_test.gd` besteht (4 Fälle); Bilder in `production/qa/evidence/karte-038-evidence.md`; Sign-off `art-director` offen

---

## Dependencies

- Depends on: None
- Unlocks: Story 029, Story 030
