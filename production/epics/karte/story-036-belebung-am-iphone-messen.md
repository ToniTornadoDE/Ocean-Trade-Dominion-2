# Story 036: Bildrate und Akku der Belebung am iPhone messen

> **Epic**: Karte und Netzdarstellung
> **Status**: Blocked — BLOCKED: braucht das iPhone 18 Pro und die Stories 029 bis 033
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Formel `bildrate`; OQ-11); Formen und Töne in `design/art/art-bible.md`, Abschnitt 3 „Belebung“
**Requirement**: `TR-karte-003`, `TR-karte-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Schließt OQ-11: misst auf dem iPhone 18 Pro, was die Belebung kostet. Bis dahin ist kein Gerätewert bekannt; `zier_fps` 10 ist nur ein Startwert.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Render-on-Demand); ADR-0008: Test- und Messinfrastruktur (§7)
**ADR Decision Summary**: `queue_redraw()` nur in den Fällen von §5; die Karte meldet ein Bild im Bild davor mit `Host.zeichnen_angekuendigt(true)`.
**ADR Version**: 2026-12-11 (ADR-0007); ADR-0008 beim Bau prüfen

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messung im Safari-Tab am Gerät; Vergleich mit und ohne Belebung über den wirksamen Wert der reduzierten Bewegung oder einen Schalter im Messbau.

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach ADR-0007 §5; reduzierte Bewegung nur über den wirksamen Wert.
- Forbidden: Kommandos senden oder den Kern direkt lesen; ein Bild erzwingen, um den Kern rechnen zu lassen.

---

## Acceptance Criteria

- [ ] **AC-33** **GIVEN** `KN_S1` mit fahrenden eigenen Rümpfen, **WHEN** 60 s Leerlauf gemessen werden, **THEN** liegt die Bildrate bei 10 ± 1, mit und ohne bewegte Belebung; ohne fahrende eigene Rümpfe und bei stehender Belebung bei höchstens 1; beim Ziehen in der Nahsicht bei mindestens 55 FPS.
- [ ] **AC-36** (Advisory) **GIVEN** 30 min Leerlauf ohne Heckwelle und Belebung, nur mit Heckwelle und mit beiden, **WHEN** der Akkuverbrauch gemessen wird, **THEN** stehen alle drei Werte im Beleg `kn-akku.md`; über das 1,5-fache des ersten Werts entscheidet der Nutzer über `welle_fps` und `zier_fps`.
- [ ] **Entscheidung** (OQ-11): Der Nutzer bestätigt oder ändert `zier_fps` und `wellen_zahl` anhand der Messwerte; das Ergebnis steht in OQ-11.

---

## Implementation Notes

- Messweg nach ADR-0008 §7; Werte unverändert aus dem Gerät übernehmen.
- Wird es zu viel, sinkt zuerst `zier_fps`, dann `wellen_zahl`.
- Alle Werte liegen in `assets/data/darstellung/karte.json`; alle Formen werden selbst gezeichnet, ohne fremde Assets.

---

## Out of Scope

- Story 023 und 024: Messungen ohne Belebung

---

## Files

- `production/qa/evidence/kn-akku.md`, `production/qa/evidence/karte-036-messung.json` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: Messwerte vom Gerät in `production/qa/evidence/kn-akku.md` und `production/qa/evidence/karte-036-messung.json`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-035-beleg-belebte-karte.md`
- Unlocks: None
