# Story 042: Ring bei Ankunft und Ablegen

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: wartet auf den Takt der Belebung in ADR-0007 §5; Wortlaut in `adr-vorschlag-b.md` (Notizordner des Koordinators, 2026-12-24), Freigabe durch den Nutzer
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 23, Hafenring); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-001`, `TR-karte-003`, `TR-karte-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar am eigenen Hafen: Kommt ein eigenes Schiff an oder legt ab, läuft einmal ein Ring nach außen.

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

- [ ] **AC-61** (Regel 23, Hafenring) **GIVEN** zwei aufeinanderfolgende Snapshots, zwischen denen zwei eigene Schiffe an Hafen 1 ankommen, **WHEN** gezeichnet wird, **THEN** läuft dort genau ein Ring und ist nach 1 500 ms weg. Bei einem fremden Schiff, unter einem Sheet, nach dem Hintergrund, nach einem Zeitsprung und bei reduzierter Bewegung läuft keiner, auch nicht später.
- [ ] **Leiser als die Marke** (Regel 17): Der Ring erreicht höchstens 50 % Knochen-Zwei und liegt unter Taktringen, Rumpf, Marke und Name.

---

## Implementation Notes

- Auslöser aus dem Vergleich zweier nacheinander gezeigter Snapshots; kein eigener Leser am Ereignisstrom.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Töne und Haptik

---

## Files

- `src/anzeige/karte/zier/hafenring.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_hafenring_test.gd` (neu)
- `production/qa/evidence/kn-hafenring.png` (neu)
- `production/qa/evidence/karte-042-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_hafenring_test.gd` besteht; `production/qa/evidence/kn-hafenring.png` + Sign-off in `production/qa/evidence/karte-042-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-029-zier-uhr-wellen-und-brandung.md`, `production/epics/karte/story-041-laufstriche.md`
- Unlocks: Story 035
