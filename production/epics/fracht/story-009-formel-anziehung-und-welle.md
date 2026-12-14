# Story 009: Formel `anziehung` und Welle

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 6; Formulas `anziehung`; AC-15, AC-16, AC-17)
**Requirement**: `TR-fracht-003`, `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story rechnet die Anziehung je Hafen und Tag als Dreieckswelle je Hafenpaar. Der Wert wird aus dem Tag gerechnet und nie fortgeschrieben, damit er nicht driftet. Die Phase je Paar kommt einmal aus `zufall_wert` mit Art `nachfrage_phase` und Index 0.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Ganzzahl-Pflicht); ADR-0005: Fachsystem-Modulvertrag (§5 Ereignisart `nachfrage_phase`)
**ADR Decision Summary**: Ganzzahlig, `rund_div` symmetrisch für negative Werte; `ab_div` nur für den Spieltag; Zufall nur über `zufall_wert` mit festem Index.
**ADR Version**: ADR-0001 2026-12-11 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: In GDScript rundet die Ganzzahldivision zur Null hin; die Kurzform `(2a + b) div (2b)` gilt für negative Werte nicht. Nur `rund_div` des Kerns verwenden.

**Control Manifest Rules (this layer)**:
- Required: `rund_div` des Kerns für negative Wellen
- Forbidden: `/` auf Ganzzahlen außerhalb von `rund_div` und `ab_div`
- Guardrail: `ab_div` genau an der Stelle des Spieltags

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-15** GIVEN amp 25, P 28, Phase 0, Schanghai (`basis` 140) und Sydney (70), WHEN `welle` und `anziehung` für Tag 0, 1, 7, 13, 14, 21 und 28 rechnen, THEN gilt die Tabelle (Tag 1: `welle` −21, Schanghai 119, Sydney 91, da −600/28 auf −21 rundet).
- [x] **AC-16** GIVEN das Paar Hamburg–Perth (amp 15, P 26) und `ZW-Stub` mit (`quelle` Hamburg, `nachfrage_phase`, 0) → 2555591991, WHEN Phase und Anziehung für den Tag rechnen, THEN ist `phase_p` 15 und gilt die Tabelle (Tage 0, 1, 11, 24, 26).
- [x] **AC-17** GIVEN `R0` mit allen sechs Start-Paaren, WHEN `anziehung` für die Tage 0 bis 400 rechnet, THEN ist die Summe aller 12 Werte an jedem Tag 1000, kein Wert liegt unter 25, und der Wert für Tag d ist gleich, ob er direkt oder nach dem Durchrechnen aller Tage davor gelesen wird.

---

## Implementation Notes

- `welle_p(tag) = rund_div(amp · (P − 2 · |2 · ((tag + phase) mod P) − P|), P)`; `mod` auf nichtnegativem Wert.
- `anziehung` wird nicht in den Zustand geschrieben, außer als aktueller Wert, den `nachfrage_wandel` setzt (Story 011); die Funktion hier ist rein.
- Die Phase zieht Fracht einmal bei der Gründung (Story 013); hier kommt sie als Parameter.

---

## Out of Scope

- Story 010: Wirkung des Faktors auf `anz_eff`
- Story 011: Ereignis, das den Tageswert in den Zustand schreibt

---

## Files

- `src/systeme/fracht/formeln/anziehung_rechnung.gd`
- `tests/unit/fracht/fracht_anziehung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_anziehung_test.gd` — must exist and pass

**Status**: [x] Created, 5 Tests grün

---

## Dependencies

- Depends on: `production/epics/fracht/story-004-regeldaten-laden-und-pruefen.md`, `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`
- Unlocks: Stories 011, 013

---

## Completion Notes

**Completed**: 2026-12-14
**Dateien**: `src/systeme/fracht/formeln/anziehung_rechnung.gd` (`AnziehungRechnung`: `spieltag_aus`, `phase`, `welle`, `welle_paar`, `anziehung`, `anziehung_aller`), `tests/unit/fracht/fracht_anziehung_test.gd`.
**Belege**: AC-15 `test_ac15_tabelle` + `test_ac15_anziehung_je_hafen`; AC-16 `test_ac16_phase_und_tabelle`; AC-17 `test_ac17_summe_boden_und_ohne_drift`; Spieltag/Mod/Fehlerzähler `test_spieltag_und_negative_phase_mod`.
**Entscheidungen**: Phase kommt als `Array[int]` in der Reihenfolge von `FrachtRegeln.paare()`; die Funktionen sind rein. `phase(w, periode)` = `zufall_bereich`, Ziehung (Quelle Hafen a, `nachfrage_phase`, Index 0) bleibt beim Aufrufer (Story 013). AC-15 nutzt P 28 über ein lokal gebautes Regelwerk (Paar Schanghai-Sydney).
