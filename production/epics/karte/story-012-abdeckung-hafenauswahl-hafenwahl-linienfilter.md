# Story 012: Abdeckung für Hafenauswahl, Hafenwahl und Linienfilter

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 12; States „Linienfilter“, „Hafenauswahl“, „Hafenwahl“; AC-37)
**Requirement**: `TR-karte-008` (Ruf-Eingänge Linienfilter, Hafenauswahl, Hafenwahl)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die übrigen Abdeckungs-Rufe von System 17. Sie teilen Abdeckung, Übergang und „der letzte Ruf gilt“ mit dem Fokus aus Story 011 und unterscheiden sich nur in dem, was frei bleibt und wie Häfen gekennzeichnet sind.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, Ruf-Schnittstellen)
**ADR Decision Summary**: Abdeckung und Kennzeichnung sind Darstellungszustand der Karte; die Wertung der Treffer bleibt bei 17, die Karte meldet Treffer unverändert nach Regel 15.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: wie Story 011 (Freistellungsmaske im Compatibility-Renderer).

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots.
- Forbidden: Referenz auf `KommandoPort`.

---

## Acceptance Criteria

- [ ] **AC-37** (Hafenauswahl) **GIVEN** `KN_M` und `FAKE_17`, **WHEN** `FAKE_17` Hafenauswahl für Rotterdam ruft, **THEN** liegt in 200 ms die Abdeckung mit 70 % auf den Ebenen 3 bis 12, frei bleiben Rotterdam, seine Marke und die eigenen Routen, die Rotterdam anlaufen; ein folgender Ruf Fokus ersetzt die Hafenauswahl (der letzte Ruf gilt).
- [ ] **Hafenwahl** (States „Hafenwahl“): In der Form „Wählen“ bleiben alle wählbaren Häfen frei, nicht erschlossene stehen hohl, gewählte tragen ihre Ziffer 1 bis 4 in Reihenfolge. In der Form „ein Hafen“ bleiben die wählbaren frei, nicht wählbare stehen hohl, der gewählte trägt einen Ring statt einer Ziffer. In der Form „nur zeigen“ bleiben nur die übergebenen Häfen einer Region frei, hohl, mit Namen, ohne Ziffern. In allen Formen meldet die Karte Treffer wie in Regel 15.
- [ ] **Linienfilter** (States „Linienfilter“): Ruft 17 den Linienfilter mit einer Linie, liegt die Abdeckung wie beim Fokus, und die Frachtpunkte zeigen nur die Ladung dieser Linie (Fracht und Nachfrage); ein Ruf von 17 beendet ihn in 200 ms.

---

## Implementation Notes

- Gemeinsamer Zustand „Abdeckung“ mit Art (Fokus, Linienfilter, Hafenauswahl, Hafenwahl-Form, Einstieg) und Freistellungsliste; ein neuer Ruf ersetzt den alten.
- Hafenwahl-Kennzeichnung (hohl, Ziffer, Ring) als eigene Einträge in Ebene 11; die Kennzeichnung ändert keine Platzwahl.
- Frachtpunkte je Linie und Richtung aus der Lesesicht von Fracht und Nachfrage; das Aussehen belegt Story 020 (Fracht AC-61).
- Übergang 200 ms; reduzierte Bewegung: Schlussbild.

---

## Out of Scope

- Story 011: Fokus und Auto-Versatz
- Story 020: Beleg Linienfilter (Fracht AC-61)
- Entscheidungs-Oberfläche: Wertung der Treffer in Hafenwahl (EO Regel 19)

---

## Files

- `src/anzeige/karte/karte_abdeckung.gd`
- `tests/integration/karte/karte_abdeckung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_abdeckung_test.gd` mit `FAKE_17`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-008-treffer.md`
- Unlocks: `production/epics/karte/story-020-beleg-frachtpunkte-filter-und-schwinden.md`
