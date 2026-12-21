# Story 008: Treffer: genau ein Ziel je Tipp nach Vorrang

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 15; Formel `treffer`; Edge Cases „Daten“ und „zwei Häfen im Trefferradius“; AC-7, AC-19)
**Requirement**: `TR-karte-008` (Ausgang Treffer mit Art, Kennung und Bildpunkt)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Tipp meldet genau ein Ziel an System 17: Brennpunkt > Hafen > eigene Linie > fremde Linie > leer. Rümpfe sind kein Ziel; ein Rumpf trifft seine Linie, ein Rumpf ohne Linie den nächsten Hafen. Der Kreis `r_hafen` gehört dem Hafen. Fehlende Darstellungsdaten: gerade Linie, Hafen ohne Lage wird weder gezeichnet noch getroffen.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Lesen aus dem Snapshot des Bildes, §7 Eingabe)
**ADR Decision Summary**: Die Antwort auf einen Tipp liest aus dem Snapshot des Bildes und wartet nicht auf den Kern; die Karte meldet nur, was getroffen wurde, und sendet nie ein Kommando.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: reine Rechnung auf der Zeichenliste; Abstand zum Bogen über die Punktfolge, die auch gezeichnet wird.

**Control Manifest Rules (this layer)**:
- Required: Treffer aus dem Snapshot des Bildes, in dem der Tipp endet.
- Forbidden: Referenz auf `KommandoPort`.

---

## Acceptance Criteria

- [ ] **AC-7** (`treffer`) **GIVEN** `KN_M` in der Übersicht, **WHEN** getippt wird, **THEN** gilt: 10 dp neben Rotterdam und 6 dp neben der Route Rotterdam–Dakar → Hafen Rotterdam; dasselbe mit Engpass in Rotterdam → Brennpunkt; auf einen fahrenden Rumpf → seine Linie; auf einen Rumpf im Reede-Feld → nächster Hafen; 23 dp neben allem → leer; gleicher Abstand zu zwei Häfen → kleinere Kennung; ist die Linie Rotterdam–Dakar aus dem Takt, meldet ein Tipp 10 dp neben Rotterdam den Hafen und ein Tipp auf den Bogen außerhalb beider Hafenkreise den Brennpunkt der Linie; bei x = 20 oder in der Freihaltezone → keine Meldung.
- [ ] **AC-19** **GIVEN** `KN_M` ohne Bögen für Rotterdam–Dakar und ohne Lage für Perth, **WHEN** gezeichnet und auf Perths Referenzlage getippt wird, **THEN** ist Rotterdam–Dakar eine gerade Linie, ein Rumpf darauf liegt auf ihr, Perth fehlt in der Zeichenliste, und der Tipp meldet nicht Perth.

---

## Implementation Notes

- Kandidat, wenn `d(z) ≤ r(z)`; Ergebnis ist der kleinste `(rang, d, kennung)`; Rang 1 Brennpunkt, 2 Hafen, 3 eigene Linie, 4 fremde Linie. `r_hafen` und `r_linie` je 22 dp aus Daten.
- Liegt der Tipp in einem Hafenkreis, sind nur Ziele dieses Hafens Kandidaten; Linien (auch mit Brennpunkt) nur außerhalb aller Hafenkreise und über ihre Rümpfe.
- Meldung: Art, Kennung, Bildpunkt; Brennpunkt mit Art und Ort. „Leer“ wird gemeldet (17 schließt damit Panel oder Fokus).
- Fremde Linie: Treffer „fremde Linie“ mit ihrer `quelle`; die Infokarte zeigt 17 (KI-Reederei AC-47, Story 017).

---

## Out of Scope

- Story 007: wann ein Tipp ein Tipp ist
- Story 013: Tipp auf Rumpf oder Frachtpunkte während eines Einstiegs-Schritts
- Story 022: Kerbe als Ziel (Nachweis AC-72; offener Abgleich)

---

## Files

- `src/anzeige/karte/treffer.gd` (neu), `src/anzeige/karte/karte.gd`
- `tests/unit/karte/karte_treffer_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_treffer_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-004-rumpfort-fremde-linien-heckwelle.md`, `production/epics/karte/story-007-gesten-erster-finger.md`
- Unlocks: `production/epics/karte/story-012-abdeckung-hafenauswahl-hafenwahl-linienfilter.md`, `production/epics/karte/story-017-beleg-nahsicht-klein-stufe1.md`
