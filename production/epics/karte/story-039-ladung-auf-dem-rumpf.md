# Story 039: Ladung auf eigenen Rümpfen

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 23, Ladung auf dem Rumpf); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-001`, `TR-karte-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sichtbar auf jedem eigenen Schiff: So viele Kisten, wie es wirklich geladen hat, eine je angefangene 30 TEU.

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

- [ ] **AC-58** (Regel 23, Ladung) **GIVEN** eigene Küstenfrachter mit 0, 1, 30, 31 und 120 TEU und ein eigener Hochseefrachter mit 300 TEU, **WHEN** gezeichnet wird, **THEN** tragen sie 0, 1, 1, 2, 4 und 10 Kisten. Ein fremder Rumpf, ein Umriss-Rumpf und jeder Rumpf im Lauf tragen keine. Mit reduzierter Bewegung sind es dieselben Zahlen.
- [ ] **Klasse bleibt lesbar** (Art Bible, Schiffe): In 14 und 22 dp Länge ist die Zahl der Laderaum-Segmente auch voll beladen und in Graustufen zu zählen.

---

## Implementation Notes

- Menge nur aus `ladung_teu` der Lesesicht Schiffe und Reisen.
- Küstenfrachter: eine Reihe zu 4. Hochseefrachter: zwei Reihen, 5 Kisten je Segment.
- Die Kisten sind Teil des Rumpf-Eintrags der Zeichenliste; Neuzeichnung nur mit dem Snapshot, kein neuer Takt.
- Besitz und Beladung stehen auch in `schiffe-und-reisen.md` (Tabelle „Klasse, Besitz, Beladung“, AC-49): Hausfarbe nur gedämpft auf den Kisten gefüllter eigener Rümpfe.
- `production/qa/evidence/sr-zustaende.png` (Schiffe und Reisen AC-49) zeigt Rümpfe ohne Kisten und entsteht mit dieser Story neu.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Story 034: Menge in der Eröffnungsfahrt

---

## Files

- `src/anzeige/karte/ebene_rumpf.gd`, `src/anzeige/karte/ebene_stehend.gd`, `src/anzeige/karte/zeichenliste.gd`, `src/anzeige/karte/karte.gd`, `assets/data/darstellung/karte.json`
- `tests/unit/karte/karte_ladung_rumpf_test.gd` (neu)
- `production/qa/evidence/kn-ladung.png` (neu), `production/qa/evidence/sr-zustaende.png` (neu aufnehmen)
- `production/qa/evidence/karte-039-evidence.md` mit Sign-off `art-director` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/unit/karte/karte_ladung_rumpf_test.gd` besteht; `production/qa/evidence/kn-ladung.png` und neu aufgenommenes `production/qa/evidence/sr-zustaende.png` + Sign-off in `production/qa/evidence/karte-039-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-018-beleg-ruempfe-und-heckwelle.md`
- Unlocks: Story 034
