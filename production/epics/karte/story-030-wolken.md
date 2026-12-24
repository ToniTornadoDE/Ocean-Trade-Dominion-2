# Story 030: Wolken mit Schatten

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

Sichtbar vor allem in der Übersicht: Sechs weiche Wolken ziehen langsam über die Karte, unter allen Zeichen.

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

- [ ] **Lesbarkeit** (Regel 17, 18): In 12 gleichmäßig verteilten Phasen hat jeder Hafenname gegen seine Kontur mindestens 4,5:1 und jede Route gegen das Meer daneben mindestens 3:1; die Aufhellung bleibt in der Übersicht bis 12 %, in der Nahsicht bis 6 %, der Schatten bis 15 %.
- [ ] **Zug** (Regel 18): Jede Wolke braucht 150 bis 290 s über die Karte, tritt außerhalb des Bildes ein und aus und überlagert in keiner Phase eine andere.
- [ ] **Stehen** (Regel 17): Bei reduzierter Bewegung und unter einem offenen Sheet stehen die Wolken an ihrem Ort.

---

## Implementation Notes

- Die 12 % brauchen die Kontur aus Story 038; ohne sie hielte ein Name auf Land nur bis 6 %. Die Grenze gilt für die Summe der Teilflecken einer Wolke.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Story 029: Takt und Zustände

---

## Files

- `src/anzeige/karte/zier/wolken.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_wolken_test.gd` (neu)
- `production/qa/evidence/kn-wolken.png` (neu)
- `production/qa/evidence/karte-030-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_wolken_test.gd` besteht; `production/qa/evidence/kn-wolken.png` + Sign-off in `production/qa/evidence/karte-030-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-029-zier-uhr-wellen-und-brandung.md`
- Unlocks: Story 035
