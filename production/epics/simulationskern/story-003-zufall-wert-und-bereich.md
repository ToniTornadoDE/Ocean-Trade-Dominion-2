# Story 003: Zufall: `zufall_wert` und `zufall_bereich`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 9; Formeln `zufall_wert`, `zufall_bereich`)
**Requirement**: `TR-kern-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Zufall wird je Ziehung aus Welt-Seed, Quelle, Ereignisart und Index abgeleitet, nicht aus einem laufenden Generator. Diese Story baut die reine Funktion (MurmurHash3 x86 32) und die Bereichsabbildung. Der Zustand mit dem letzten Index folgt in Story 004.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1)
**ADR Decision Summary**: Der Kern ist ganzzahlig und deterministisch; Zufall ist eine zustandslose Funktion über vier Eingaben mit festen Testvektoren für Chrome und Safari. Der Kern nutzt keinen freien Zufall.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die 32-Bit-Multiplikation läuft über `mul32` in 64-Bit-`int`, kein Überlauf. Bitgleichheit in Chrome und Safari ist im Golden-Run (Story 043) erneut zu belegen. Kein `randi()`, kein `RandomNumberGenerator`.

**Control Manifest Rules (this layer)**:
- Required: Der Kern nutzt keinen freien Zufall; der Welt-Seed ist 0 bis 2^32−1
- Forbidden: `Time`, `OS`, `Engine` im Kern
- Guardrail: Das größte Zwischenprodukt liegt unter 2^48 + 2^32

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-11** GIVEN Testvektoren einer externen MurmurHash3-x86-32-Referenz, WHEN `zufall_wert` sie rechnet, THEN stimmen alle bitgenau, und `mul32(7, 0xCC9E2D51)` ergibt 2555591991.
- [x] **AC-12** GIVEN (Wert, n) = (2555591991, 100), (2^32−1, 2^31), (w, 1), (w, 0), WHEN `zufall_bereich` rechnet, THEN sind die Ergebnisse 59, 2^31−1, 0, 0, und E steigt nur im Fall n = 0 um 1.

---

## Implementation Notes

- `zufall_wert = fmix32(mix(mix(mix(welt_seed, quelle), ereignisart), index) XOR 12)`; Konstanten c1 = 0xCC9E2D51, c2 = 0x1B873593.
- `mul32(a, b) = (a · (b & 0xFFFF) + (((a · (b >> 16)) & 0xFFFF) << 16)) & 0xFFFFFFFF`; `rotl32`, `mix`, `fmix32` laut GDD.
- `zufall_bereich = (zufall_wert · n) >> 32`, n von 1 bis 2^31; n = 0 ergibt 0 und erhöht E (Zähler aus Story 002).
- Die Testvektoren der Referenz stehen als Fixture in `tests/fixtures/simulationskern/`, nicht als Zahlen im Testcode (Ausnahme: die Grenzfälle, deren Zahl der Punkt ist).
- Die Verteilung bei den tatsächlichen Eingaben ist ungemessen (GDD Open Questions); sie wird vor dem ersten Golden-Run geprüft und ist nicht Teil dieser Story.

---

## Out of Scope

- Story 004: Index-Prüfung und Zustand „letzter Index“
- Story 043: Bitgleichheit im Browser

---

## Files

- `src/kern/zufall.gd`
- `tests/fixtures/simulationskern/murmur3_vektoren.json`
- `tests/unit/simulationskern/simulationskern_zufall_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_zufall_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests, bestanden; Vektoren in `tests/fixtures/simulationskern/murmur3_vektoren.json`

---

## Dependencies

- Depends on: `story-002-festkomma-arithmetik.md` (Fehlerzähler)
- Unlocks: `story-004-zufall-index-pruefung.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: alle Kriterien bestanden, keine zurückgestellt
**Deviations**: Keine. Bitgleichheit in Chrome und Safari bleibt Story 043, nicht Teil dieser Story.
**Test Evidence**: `tests/unit/simulationskern/simulationskern_zufall_test.gd` (10 Tests, bestanden; Vektoren in `tests/fixtures/simulationskern/murmur3_vektoren.json`); Suite `bash tools/ci/run-tests.sh` Exit 0, 297 Tests
**Reviewed by**: self, no independent review (/code-review manuell durchgeführt: APPROVED WITH SUGGESTIONS)

## Calls beyond the design
- `zufall_bereich` mit n > 2^31 liefert wie n = 0 das Ergebnis 0 und zählt E (`zufall.gd`); die Story nennt nur n = 0. · kept 2026-12-13
