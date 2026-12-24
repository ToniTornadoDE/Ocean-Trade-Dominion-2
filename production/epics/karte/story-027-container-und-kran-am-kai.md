# Story 027: Container am Kai und stehender Kran

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 17 und 19); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-001`, `TR-karte-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar in der Nahsicht: Neben jedem Hafen einer eigenen Linie stehen ein Kran und so viele Kisten, wie Fracht mit Weg im eigenen Netz wartet. Nichts bewegt sich; die Zahl wechselt nur mit dem Snapshot.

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

- [x] **AC-52** (Regel 19, Container) **GIVEN** ein Hafen einer eigenen Linie in der Nahsicht, **WHEN** 0, 29, 30, 120, 480 und 900 TEU mit Weg warten, **THEN** stehen dort 0, 0, 1, 4, 16 und 16 Kisten. 120 TEU ohne Weg ergeben 0. In der Übersicht und an einem Hafen ohne eigene Linie steht keine Kiste.
- [x] **Platz** (Regel 17 und 19): Kran und Stapel wählen nach dem Reede-Feld, immer mit der Ausdehnung von 16 Kisten. Ist kein Platz frei, entfallen beide zusammen. Platzwahl von Name, Frachtpunkten, Marke und Reede-Feld ist mit und ohne Kai-Zier gleich.
- [x] **Zeichenliste und Treffer** (Teil von AC-48): Zeichenliste, Treffer, Kommando-Log und Prüfsumme sind mit und ohne Kai-Zier gleich.

---

## Implementation Notes

- Quelle der TEU ist dieselbe wie für die gefüllten Frachtpunkte (Story 019); keine zweite Zählung. Fehlt die Lesesicht, stehen keine Kisten.
- Gezeichnet auf Z2, Neuzeichnung nur zusammen mit einem neuen Snapshot, der Zahl oder Platz ändert (ADR-0007 §5, erster Fall).
- Kisten in Hausfarbe und Knochen-Zwei zu je 70 %.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Story 033: Haken bewegt sich
- Story 034: Kisten in der Eröffnungsfahrt

---

## Files

- `src/anzeige/karte/zier/kai_zier.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_kai_zier_test.gd` (neu)
- `production/qa/evidence/kn-kai.png` (neu)
- `production/qa/evidence/karte-027-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_kai_zier_test.gd` besteht; `production/qa/evidence/kn-kai.png` + Sign-off in `production/qa/evidence/karte-027-evidence.md`.

**Status**: [~] In Review: `tests/unit/karte/karte_kai_zier_test.gd` besteht (11 Fälle); Bilder in `production/qa/evidence/karte-027-evidence.md`; Sign-off `art-director` offen

---

## Dependencies

- Depends on: Schnitt des Untergrunds aus Paket D (`Karte.zier_ueber_meer()`, `Karte.zier_ueber_land()`; beim Anlegen dieser Story noch nicht committet), `production/epics/karte/story-019-beleg-frachtpunkte-stufen.md`
- Unlocks: Story 033, Story 034
