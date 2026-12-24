# Story 037: Vorschau der ersten Fernlinie

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 22); Ruf aus `design/gdd/einstieg.md` (Ziel Z3)
**Requirement**: `TR-karte-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar in Ruhe, solange das Ziel „erste Fernlinie“ steht: Eine stehende Messing-Strichelung zeigt den Kurs vom Heimathafen zum Zielhafen.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Lesen über Snapshots, §5 Render-on-Demand)
**ADR Decision Summary**: `queue_redraw()` nur in den Fällen von §5; die Karte meldet ein Bild im Bild davor mit `Host.zeichnen_angekuendigt(true)`.
**ADR Version**: 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Strichelung wie die Prognose (Story 021).

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach ADR-0007 §5; reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Kommandos senden oder den Kern direkt lesen; ein Bild erzwingen, um den Kern rechnen zu lassen.

---

## Acceptance Criteria

- [x] **AC-57** (Regel 22, Vorschau) **GIVEN** `FAKE_19` ruft die Vorschau Hamburg–New York ohne eigene Linie dazwischen, **WHEN** gezeichnet, getippt und danach eine Linie zwischen beiden angelegt wird, **THEN** steht zuerst eine Messing-Strichelung auf Ebene 6, die sich zwischen zwei Bildern nicht bewegt, ein Tipp darauf meldet keine Vorschau, und mit der Linie ist sie weg.
- [ ] **Nur in Ruhe** (Regel 22): In Lauf, Fokus, Einstieg, Eröffnungsfahrt und Nachweis-Folge fehlt die Vorschau; in Ruhe steht sie wieder da. Ruf und Ende lösen je genau eine Neuzeichnung aus.

---

## Implementation Notes

- Bogen zwischen zwei Häfen wie bei einer Route; Strichmaß und Stärke der kleinsten Prognose-Stufe aus den vorhandenen Werten.
- Als Eintrag der Zeichenliste auf Ebene 6; sie ist ein Zeichen, keine Zier.

---

## Out of Scope

- Zielkarte und Zielzeile (Einstieg, Entscheidungs-Oberfläche)
- Laufende Striche des Entwurfs: Kein Zeichen einer Entscheidung bewegt sich dauerhaft

---

## Files

- `src/anzeige/karte/karte.gd`
- `tests/unit/karte/karte_vorschau_test.gd` (neu)
- `production/qa/evidence/kn-vorschau.png` (neu)
- `production/qa/evidence/karte-037-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_vorschau_test.gd` besteht; `production/qa/evidence/kn-vorschau.png` + Sign-off in `production/qa/evidence/karte-037-evidence.md`.

**Status**: [~] In Review: `tests/unit/karte/karte_vorschau_test.gd` besteht (10 Fälle); Bilder in `production/qa/evidence/karte-037-evidence.md`; Eröffnungsfahrt erst mit Story 034 prüfbar; Sign-off `art-director` offen

---

## Dependencies

- Depends on: `production/epics/karte/story-021-beleg-bahnen-prognose-und-nachweis.md`
- Unlocks: Ziel Z3 in `design/gdd/einstieg.md`
