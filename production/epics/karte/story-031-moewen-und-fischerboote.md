# Story 031: Möwen und Fischerboote

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: wartet auf den Takt der Belebung in ADR-0007 §5; Wortlaut in `adr-vorschlag-b.md` (Notizordner des Koordinators, 2026-12-24), Freigabe durch den Nutzer
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 17 und 18); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-001`, `TR-karte-006`, `TR-karte-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar in beiden Ausschnitten: Möwen kreisen um Häfen, kleine Fischerboote dümpeln abseits der Routen.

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

- [ ] **Abstand** (Teil von AC-51): In `KN_M` und `KN_S1`, Übersicht und Nahsicht, hält in 12 Phasen jede Möwe und jedes Boot 12 dp zu Namen, Zahlen, Frachtpunkten, Marken, Kerben und Bahnenband, jedes Boot auch zu Routen. Ohne freien Platz entfällt das Element.
- [ ] **Form** (Regel 17, 18): Kein Winkel unter 90 Grad; Boote höchstens 8 dp, ohne Bug und Laderaum-Segment; in der Übersicht Faktor `zier_klein` 0,5.
- [ ] **Reduzierte Bewegung** (Teil von AC-50): Möwen fehlen, Boote stehen.

---

## Implementation Notes

- Der freie Platz wird nur zusammen mit der Platzwahl geprüft (Regel 11), mit der ganzen Bahn des Elements.
- Ton Knochen-Zwei 50 %, nie volles Knochenweiß.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Töne von Möwen (kein Ton im MVP)

---

## Files

- `src/anzeige/karte/zier/tiere_und_boote.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_tiere_und_boote_test.gd` (neu)
- `production/qa/evidence/kn-moewen-boote.png` (neu)
- `production/qa/evidence/karte-031-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_tiere_und_boote_test.gd` besteht; `production/qa/evidence/kn-moewen-boote.png` + Sign-off in `production/qa/evidence/karte-031-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-029-zier-uhr-wellen-und-brandung.md`
- Unlocks: Story 035
