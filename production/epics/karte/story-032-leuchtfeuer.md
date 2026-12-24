# Story 032: Leuchtfeuer am Heimathafen

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: wartet auf den Takt der Belebung in ADR-0007 §5; Wortlaut in `adr-vorschlag-b.md` (Notizordner des Koordinators, 2026-12-24), Freigabe durch den Nutzer
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 17 und 18); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-001`, `TR-karte-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar am Heimathafen: Ein Lichtpunkt an der Küste mit einem weichen Kegel, der sich langsam dreht.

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

- [ ] **Umlauf** (Regel 18): Der Kegel dreht sich in 9 s einmal gleichmäßig; Punkt und Kegel blinken nie. Keine Fläche wechselt mehr als 3-mal je Sekunde.
- [ ] **Ausblenden** (Regel 17, 18): In Richtung von Land, Namen und Marken ist der Kegel unsichtbar; jeder Name hat in 12 Phasen gegen seine Kontur mindestens 4,5:1.
- [ ] **Reduzierte Bewegung** (Teil von AC-50): Der Kegel fehlt, der Punkt steht. Ohne Heimathafen in der Lesesicht fehlen beide.

---

## Implementation Notes

- Heimathafen aus der Lesesicht von Reederei-Identität.
- Punkt 40 %, Kegel höchstens 25 % Deckkraft, warmes Weiß.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Leuchtfeuer an anderen Häfen

---

## Files

- `src/anzeige/karte/zier/leuchtfeuer.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_leuchtfeuer_test.gd` (neu)
- `production/qa/evidence/kn-leuchtfeuer.png` (neu)
- `production/qa/evidence/karte-032-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_leuchtfeuer_test.gd` besteht; `production/qa/evidence/kn-leuchtfeuer.png` + Sign-off in `production/qa/evidence/karte-032-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-029-zier-uhr-wellen-und-brandung.md`
- Unlocks: Story 035
