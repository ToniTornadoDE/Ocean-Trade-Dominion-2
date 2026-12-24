# Story 040: Eigene Rümpfe schaukeln sanft

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: wartet auf den Takt der Belebung in ADR-0007 §5; Wortlaut in `adr-vorschlag-b.md` (Notizordner des Koordinators, 2026-12-24), Freigabe durch den Nutzer
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 23, Schaukeln); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-002`, `TR-karte-003`, `TR-karte-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar in beiden Ausschnitten: Eigene Schiffe liegen nicht starr, sondern wiegen sich leicht im Wasser.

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

- [ ] **AC-59** (Regel 23, Schaukeln) **GIVEN** ein fahrender und ein stehender eigener Rumpf und ein fremder, **WHEN** 60 gleichmäßig verteilte Phasen gezeichnet werden, **THEN** weichen die eigenen höchstens 3 Grad und 0,5 dp von `rumpf_ort` und Bugrichtung ab, der fremde nie, und das Treffer-Rechteck bleibt gleich. Unter einem Sheet stehen sie still, bei reduzierter Bewegung gerade.
- [ ] **Takt** (Regel 23): Fahrende Rümpfe schaukeln im Bewegungstakt der Heckwelle. Liegen nur stehende eigene Rümpfe im Bild, zeichnet die Karte mit `zier_fps`.

---

## Implementation Notes

- Phase aus Zier-Uhr und `quelle`; Neigung und Hub nur beim Zeichnen, nie in `rumpf_ort`.
- Der Anteil für fahrende Rümpfe braucht den ADR-Nachtrag nicht, der für stehende schon.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Fremde Rümpfe

---

## Files

- `src/anzeige/karte/zier/schaukeln.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_schaukeln_test.gd` (neu)
- `production/qa/evidence/kn-schaukeln.png` (neu)
- `production/qa/evidence/karte-040-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_schaukeln_test.gd` besteht; `production/qa/evidence/kn-schaukeln.png` + Sign-off in `production/qa/evidence/karte-040-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-029-zier-uhr-wellen-und-brandung.md`
- Unlocks: Story 035
