# Story 019: Bauwerkzeug, Hafenabstand und Referenzraum

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Das Werkzeug prüft Hafenabstand (`sehne_min`) und den Referenzraum 390 × 844 dp offline und bricht bei jedem Verstoß mit Nennung des Punkts ab.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless-Lauf; keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: `sehne_min` aus `werkzeug.json`; Abbruch nennt Hafen, Paar oder Punkt.
- Forbidden: Prüfung auf dem Gerät.
- Guardrail: Grenzwerte werden exakt geprüft (39 dp fällt durch, 40 dp besteht; x = 390 besteht, x = 391 fällt durch).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Edge Cases, AC-08, AC-31):*

- [ ] Zwei Häfen im Abstand von 39 dp brechen den Build ab; im Abstand von 40 dp läuft er weiter.
- [ ] Ein Hafen auf x = 390 lässt den Build weiterlaufen; auf x = 391 bricht er ab und nennt den Punkt; entsprechend für y = 844 und 845.
- [ ] Ein Verbindungspunkt außerhalb des Referenzraums bricht ebenfalls ab und nennt den Punkt; ein Kontrollpunkt darf außerhalb des Bildes liegen (x −250 bis 650, y −200 bis 1100).

---

## Implementation Notes

*Aus GDD Formeln (Kartenlänge, Variablen A, B, K):*

`tools/weltdaten/lage_pruefung.gd` mit `hafenabstand_pruefen` und `referenzraum_pruefen`. Die Abstandsprüfung rechnet im Quadrat ohne Wurzel für ganzzahlige Punkte, damit die Grenze 40 exakt ist.

---

## Out of Scope

- Story 022: Ausgabe der Verstöße im Lauf.

---

## Files

- `tools/weltdaten/lage_pruefung.gd`
- `tests/unit/weltdaten_bau/weltdaten_bau_lage_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_lage_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-014-bau-kartenlaenge-startwert.md`
- Unlocks: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`
