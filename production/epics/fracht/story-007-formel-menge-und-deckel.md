# Story 007: Formel `menge` und Deckel

> **Epic**: Fracht und Nachfrage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 4 und 5; Formulas `menge`, `deckel_teu`; AC-4, AC-6)
**Requirement**: `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story rechnet die Menge einer neuen Ladung in Stufen und kappt sie am Deckel je (Ursprung, Ziel). Außerdem prüft sie, dass umgeladene oder zurückgegebene Ladung zum Deckel zählt, aber nie abgewiesen wird.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Ganzzahl-Pflicht)
**ADR Decision Summary**: Alle Rechnungen sind ganzzahlig; `ab_div` gilt nur an den drei benannten Stellen, eine davon die Zahl der Stufen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: `rund_div` überall, `ab_div` nur für `stufen`
- Forbidden: `float`, `/` auf Ganzzahlen
- Guardrail: Die Funktion ist wirkungsfrei

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [ ] **AC-4** GIVEN `R0` (6 Stufen), WHEN `menge` mit `w1` und `wartend_ij` rechnet, THEN gilt die Tabelle (1234567890/0 → 20; 0/0 → 10; 2^32 − 1/0 → 60; 1234567890/590 → 10; 2^32 − 1/599 → 1).
- [ ] **AC-6 (Annahme am Deckel)** GIVEN Hamburg mit 590 wartenden TEU nach Rotterdam, WHEN über `ladung_abgeben` am Hafen Hamburg ein Posten von 40 TEU mit Ziel Rotterdam ankommt, THEN wird er angenommen, Hamburg → Rotterdam hat 630 wartende TEU, F bleibt 0, und bei den nächsten 20 `fracht_entsteht` mit Rückfallwerten entsteht keine Ladung nach Rotterdam. Nach dem Laden von 40 TEU (590 übrig) ist Rotterdam wieder Ziel.

---

## Implementation Notes

- `stufen = ab_div(menge_max − menge_min, schritt) + 1`; Test der Tabelle `ab_div`/`rund_div` aus AC-72 steht in Story 025.
- Der Deckel-Ausschluss in AC-6 verwendet `ziel` aus Story 006; der Test setzt die Ladung über `ladung_anlegen`. Der Teil „bei den nächsten 20 `fracht_entsteht`“ läuft erst nach Story 012; bis dahin prüft der Test die Zielmenge `K_i` direkt, und die Ereignis-Prüfung ergänzt Story 012.

---

## Out of Scope

- Story 012: Ereignis und Planung
- Story 020: Ablieferung am Zielhafen (`ladung_abgeben`) mit Warten und Meldung

---

## Files

- `src/systeme/fracht/formeln/menge_rechnung.gd`
- `tests/unit/fracht/fracht_menge_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_menge_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-004-regeldaten-laden-und-pruefen.md`, `production/epics/fracht/story-006-formel-ziel.md`
- Unlocks: `production/epics/fracht/story-012-ereignis-fracht-entsteht.md`
