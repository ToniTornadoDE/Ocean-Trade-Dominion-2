# Story 041: Laufstriche auf eigenen Linien

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: wartet auf den Takt der Belebung in ADR-0007 §5; Wortlaut in `adr-vorschlag-b.md` (Notizordner des Koordinators, 2026-12-24), Freigabe durch den Nutzer
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 8 und 23, Laufstriche); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-003`, `TR-karte-011`, `TR-karte-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar auf jeder eigenen Linie mit Schiff: Kurze helle Striche wandern langsam die Route entlang.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Render-on-Demand)
**ADR Decision Summary**: `queue_redraw()` nur in den Fällen von §5; die Karte meldet ein Bild im Bild davor mit `Host.zeichnen_angekuendigt(true)`.
**ADR Version**: 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Bilder und Zeitstempel über das Playwright-Plugin im Web-Build, mit fester Phase der Zier-Uhr.

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach ADR-0007 §5; reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Kommandos senden oder den Kern direkt lesen; ein Bild erzwingen, um den Kern rechnen zu lassen.

---

## Acceptance Criteria

- [ ] **AC-60** (Regel 23, Laufstriche) **GIVEN** eine eigene Linie mit Schiff, eine ohne Schiff und eine fremde, **WHEN** zwei Bilder im Abstand von 1 s entstehen, **THEN** haben nur auf der ersten Striche ihren Ort um 5 dp in Richtung `hin` verschoben, die anderen haben keine, und kein Strich liegt über Hafen, Rumpf, Name oder Marke. Bei reduzierter Bewegung fehlen sie.
- [ ] **Verwechslung** (Regel 23): In Graustufen sind Laufstriche von Stundenmarken, Heckwelle, Prognose und Nachweislinie zu unterscheiden.

---

## Implementation Notes

- Eigene Zierebene Z3 über Ebene 4 und unter Ebene 5; dafür liegen auch die Linien (Ebenen 3 und 4) auf eigenen CanvasItems, wie Meer und Land.
- Striche in einem Aufruf je Bild zeichnen.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Laufende Striche auf der Vorschau (Story 037)

---

## Files

- `src/anzeige/karte/zier/laufstriche.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_laufstriche_test.gd` (neu)
- `production/qa/evidence/kn-laufstriche.png` (neu)
- `production/qa/evidence/karte-041-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_laufstriche_test.gd` besteht; `production/qa/evidence/kn-laufstriche.png` + Sign-off in `production/qa/evidence/karte-041-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-029-zier-uhr-wellen-und-brandung.md`
- Unlocks: Story 035, Story 042
