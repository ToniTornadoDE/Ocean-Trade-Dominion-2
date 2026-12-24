# Story 033: Der Kran arbeitet, wenn ein Schiff am Kai liegt

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: wartet auf den Takt der Belebung in ADR-0007 §5; Wortlaut in `adr-vorschlag-b.md` (Notizordner des Koordinators, 2026-12-24), Freigabe durch den Nutzer
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 17 und 19); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-001`, `TR-karte-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar in der Nahsicht: Liegt ein eigenes Schiff am Kai, fährt der Kranhaken; sonst steht er.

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

- [ ] **AC-53** (Regel 19, Kran) **GIVEN** ein Hafen einer eigenen Linie, **WHEN** kein eigenes Schiff, eines in „Wartet auf Kai“, eines „Am Kai“ und eines in „Wartet auf Abfahrt“ dort liegt, **THEN** bewegt sich der Haken nur im dritten Fall, und er trägt keine Kiste.
- [ ] **Stehen** (Regel 17): Bei reduzierter Bewegung und unter einem offenen Sheet steht der Haken auch mit Schiff am Kai.

---

## Implementation Notes

- Zustand „Am Kai“ kommt aus der Lesesicht von Schiffe und Reisen; der Kran startet und hält mit dem Snapshot.
- Bewegung aus der Zier-Uhr mit `zier_fps`.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Kisten am Haken im laufenden Spiel: Die Lesesicht nennt nicht, ob gelöscht oder geladen wird
- Story 034: Umschlag in der Eröffnungsfahrt

---

## Files

- `src/anzeige/karte/zier/kran.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_kran_test.gd` (neu)
- `production/qa/evidence/kn-kran.png` (neu)
- `production/qa/evidence/karte-033-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_kran_test.gd` besteht; `production/qa/evidence/kn-kran.png` + Sign-off in `production/qa/evidence/karte-033-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-029-zier-uhr-wellen-und-brandung.md`, `production/epics/karte/story-027-container-und-kran-am-kai.md`
- Unlocks: Story 034, Story 035
