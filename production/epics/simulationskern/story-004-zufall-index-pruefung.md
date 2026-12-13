# Story 004: Zufall: Ziehungsindex, Wiederholung und Unabhängigkeit

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 9, Edge Cases „Zufall, Puffer und Grenzen“)
**Requirement**: `TR-kern-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Index einer Ziehung zählt je Quelle und Ereignisart und muss streng steigen. Der letzte Index liegt im Zustand und beginnt bei −1. Diese Story baut die Ziehungs-Schnittstelle auf `zufall_wert` und die Prüfung, die im Spielerbetrieb ebenfalls gilt.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1)
**ADR Decision Summary**: Zufall hängt nur von Seed, Quelle, Ereignisart und logischem Index ab, nie von der Zahl anderer Ziehungen. Das hält unbeteiligte Ziehungen über Verläufe hinweg gleich.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Zustand „letzter Index je (Quelle, Ereignisart)“ liegt in einem sortierten Array oder einer nach Schlüssel durchlaufenen Struktur; `Dictionary`-Iteration ist verboten, gezielter Zugriff per Schlüssel ist erlaubt.

**Control Manifest Rules (this layer)**:
- Required: Container im Zustand geordnet durchlaufen
- Forbidden: `Dictionary`-Iteration im Kern
- Guardrail: Ein Verstoß gegen den strengen Index erhöht E und ändert den letzten Index nicht

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-13** GIVEN zwei Läufe, von denen einer zusätzliche Ziehungen einer anderen Quelle macht, WHEN Quelle q mit Art a und Index i zieht, THEN ist der Wert in beiden Läufen gleich.
- [x] **AC-14** GIVEN für (q, a) wurde Index i gezogen, WHEN derselbe Index erneut gezogen wird, THEN ist der Wert derselbe, und E steigt um 1.
- [x] **AC-15** GIVEN (q, a) ohne bisherige Ziehung, WHEN die Indizes 0, 5, 3 und 6 nacheinander gezogen werden, THEN sind 0, 5 und 6 fehlerfrei, und nur bei 3 steigt E um 1.

---

## Implementation Notes

- Der Zustand führt je (Quelle, Ereignisart) den letzten Index, Startwert −1; 0 ist ein gültiger erster Index.
- Ein Verstoß liefert trotzdem den Wert der Funktion (AC-14: derselbe Wert), zählt E und lässt den letzten Index unverändert.
- Mehrere Ziehungen derselben Reise brauchen eigene Ereignisarten oder einen zusammengesetzten Index; das legt das besitzende System fest, nicht diese Story.
- `ART_PROGNOSE_SEED` ist reserviert und keine Ziehung nach Regel 9 (Story 026).
- Der Abschnitt wird über den Wertbaum (Story 001) serialisierbar angelegt, ohne dass diese Story schon speichert.

---

## Out of Scope

- Story 026: Ersatz-Seed im Fork
- Story 014: Der Zustand als Teil der Prüfsumme

---

## Files

- `src/kern/zufall_zustand.gd`
- `tests/unit/simulationskern/simulationskern_zufall_index_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_zufall_index_test.gd` — must exist and pass

**Status**: [x] Created, 11 Tests, bestanden

---

## Dependencies

- Depends on: `story-003-zufall-wert-und-bereich.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: alle Kriterien bestanden, keine zurückgestellt
**Deviations**: Keine.
**Test Evidence**: `tests/unit/simulationskern/simulationskern_zufall_index_test.gd` (11 Tests, bestanden); Suite `bash tools/ci/run-tests.sh` Exit 0, 297 Tests
**Reviewed by**: self, no independent review (/code-review manuell durchgeführt: APPROVED WITH SUGGESTIONS)

## Calls beyond the design
- Ein Index über 2^32−1 zählt getrennt vom Indexverstoß, ein Aufruf kann E um 2 erhöhen (`zufall_zustand.gd`); das entspricht dem GDD-Edge-Case. · kept 2026-12-13
