# Story 020: Uhr-Plausibilität und Rückfrage

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Edge Cases „Uhr“; States and Transitions; Tuning Knob `uhr_plausibel_s`)
**Requirement**: `TR-kern-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liegt die Uhr mehr als `uhr_plausibel_s` (8 640 000 s, vorläufig) nach der Spielzeit, rechnet der Kern nicht, bleibt in Laden oder wechselt dorthin und fragt, ob das angezeigte Datum stimmt. „Ja“ holt vollständig und ohne Deckel nach, „Nein“ rechnet nicht und fragt beim nächsten Start erneut. Der Wechsel aus Live oder Pausiert nach Nachholen prüft dasselbe.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1 und 3)
**ADR Decision Summary**: Die Prüfung „Uhr unplausibel“ bleibt im Kern (ADR-0002 §1); `uhr_plausibel_s` ist ein Klasse-B-Wert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Die Schwelle liest der Test aus der Klasse-B-Datei, nie aus einer Konstante im Test.

**Control Manifest Rules (this layer)**:
- Required: Klasse-B-Werte kommen aus `vorgaben.json`; Schwellen liest ein Test aus der Datei
- Required: Der Kern schreibt nach „Nein“ nichts und fragt beim nächsten Start erneut
- Forbidden: Rechnen vor der Antwort

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-25** GIVEN die Uhr liegt genau `uhr_plausibel_s` beziehungsweise den Wert + 1 nach der Spielzeit, WHEN geladen wird, THEN rechnet der Kern im ersten Fall, im zweiten bleibt er in Laden mit 0 Ereignissen und fragt; „Ja“ holt vollständig nach, „Nein“ rechnet nicht und fragt beim nächsten Start erneut.
- [ ] **AC-59** GIVEN Live beziehungsweise Pausiert und eine Uhr `uhr_plausibel_s` + 1 nach der Spielzeit, WHEN der Übergang nach Nachholen ansteht, THEN wechselt der Kern nach Laden, rechnet 0 Ereignisse und stellt die Uhr-Rückfrage.

---

## Implementation Notes

- Die Rückfrage erscheint im Kern-Status (`LesesichtPort.kern_status()`) als Zustand Laden mit Grund; die UI-Fläche gehört der Entscheidungs-Oberfläche.
- Die Antwort ist ein Aufruf am Kern (Name legt die Story fest und dokumentiert ihn); „Nein“ lässt den Spielstand unverändert.
- Ungültige Uhrwerte (−1, 2^33) behandelt Story 013.

---

## Out of Scope

- Story 013: ungültige Uhr
- UI-Epic: Darstellung der Rückfrage

---

## Files

- `src/kern/uhr_pruefung.gd`
- `tests/unit/simulationskern/simulationskern_uhr_rueckfrage_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_uhr_rueckfrage_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-013-spielzeit-und-zielzeit.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`
- Unlocks: None
