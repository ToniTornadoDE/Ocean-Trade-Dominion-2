# Story 028: Kielwasser neben fahrenden eigenen Rümpfen

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 9, 17 und 20); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-003`, `TR-karte-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar in Übersicht und Nahsicht: Neben jedem fahrenden eigenen Rumpf laufen kurze helle Striche nach hinten. Sie nutzen den vorhandenen Takt der Heckwelle.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Render-on-Demand); ADR-0009: Web-Plattform-Bündel (§7 reduzierte Bewegung)
**ADR Decision Summary**: `queue_redraw()` nur in den Fällen von §5; die Karte meldet ein Bild im Bild davor mit `Host.zeichnen_angekuendigt(true)`.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Bilder und Zeitstempel über das Playwright-Plugin im Web-Build, mit fester Phase der Zier-Uhr.

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach ADR-0007 §5; reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Kommandos senden oder den Kern direkt lesen; ein Bild erzwingen, um den Kern rechnen zu lassen.

---

## Acceptance Criteria

- [x] **AC-54** (Regel 20, Kielwasser) **GIVEN** ein fahrender eigener Rumpf fern von Häfen, dazu ein stehender eigener und ein fahrender fremder, **WHEN** gezeichnet wird, **THEN** hat nur der erste ein Kielwasser, höchstens 6 dp neben der Rumpfkante und 8 dp hinter dem Heck; seine drei Marken der Heckwelle sind unverändert. Auf dem Hafenpunkt des Starthafens liegt kein Strich.
- [x] **Takt** (Regel 20): Mit Kielwasser zeichnet die Karte im Leerlauf so viele Bilder wie ohne, nämlich `welle_fps`. Rumpf und Kielwasser zeigen in jedem Bild denselben Ort.
- [x] **Abstand** (Teil von AC-51): Kein Strich liegt näher als 12 dp an Namen, Zahlen, Frachtpunkten, Marken oder Kerben; er entfällt in diesem Bild.
- [x] **Aus** (Regel 9, 20): Bei reduzierter Bewegung und im Lauf fehlt das Kielwasser; Umschalten wirkt sofort.

---

## Implementation Notes

- Dauer und Phase wie die Heckwelle (`heckwelle_ms`, `quelle mod 1600`).
- Gezeichnet auf Z2 in einem Aufruf für alle Rümpfe, wie die Heckwellen; ausgelöst vom vorhandenen Bewegungstakt (ADR-0007 §5, vierter Fall).
- Die Regel zum Hafenpunkt des Starthafens ist dieselbe wie bei der Heckwelle (AC-47).
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Heckwelle selbst (Story 004, 018), sie bleibt unverändert
- Story 036: Kosten am Gerät

---

## Files

- `src/anzeige/karte/zier/kielwasser.gd` (neu), `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_kielwasser_test.gd` (neu)
- `production/qa/evidence/kn-kielwasser.png` (neu)
- `production/qa/evidence/karte-028-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_kielwasser_test.gd` besteht; `production/qa/evidence/kn-kielwasser.png` + Sign-off in `production/qa/evidence/karte-028-evidence.md`.

**Status**: [~] `production/qa/evidence/karte-028-evidence.md`, `tests/unit/karte/karte_kielwasser_test.gd` (11 Fälle bestehen); nur Bildabnahme offen

---

## Dependencies

- Depends on: Schnitt des Untergrunds aus Paket D (`Karte.zier_ueber_meer()`, `Karte.zier_ueber_land()`; beim Anlegen dieser Story noch nicht committet), `production/epics/karte/story-018-beleg-ruempfe-und-heckwelle.md`
- Unlocks: Story 034
