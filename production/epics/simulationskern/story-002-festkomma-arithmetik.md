# Story 002: Festkomma-Arithmetik mit Fehlerzähler

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 7; Formel `rund_div`, `fest_mul`, `fest_div`)
**Requirement**: `TR-kern-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern rechnet nur mit Ganzzahlen. Diese Story baut die Rundungs- und Sättigungsfunktionen, die alle Fachsysteme nutzen, und den Fehlerzähler E, der bei Überlauf und Division durch null steigt. Sie hat keine Abhängigkeit und kann zuerst laufen.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1)
**ADR Decision Summary**: Der Kern besteht aus knotenfreien `RefCounted`-Klassen und rechnet ohne Fließkomma. Überlauf sättigt, Division durch null ergibt 0, beides erhöht den Fehlerzähler im Zustand.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `int` ist im Web-Build 64 Bit (Spike 1). GDScript teilt Ganzzahlen Richtung null; `%` bei negativen Werten wird nicht benutzt, der Rest läuft über Multiplikation.

**Control Manifest Rules (this layer)**:
- Required: Alle Werte im Zustand sind Ganzzahlen oder Festkomma
- Forbidden: Fließkomma-Typen, -Literale und transzendente Funktionen im Kern (AC-02, Story 021)
- Guardrail: Der Fehlerzähler E sättigt bei 2^63−1 und gehört zur Prüfsumme

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-07** GIVEN die Eingaben (4135575, 1000), (−4135575, 1000), (−500, 1000), (−7, 2), (7, −2), WHEN `rund_div` rechnet, THEN sind die Ergebnisse 4136, −4136, −1, −4, −4, und E bleibt unverändert.
- [x] **AC-08** GIVEN `rund_div(5, 0)` und ein `fest_mul`, dessen Betragsprodukt 2^63−1 übersteigt, WHEN gerechnet wird, THEN ist das Ergebnis 0 beziehungsweise ±(2^63−1) mit korrektem Vorzeichen, und E steigt je Fall um 1.
- [x] **AC-09** GIVEN `fest_mul(a, 0)` und `fest_mul(0, b)`, WHEN gerechnet wird, THEN ist das Ergebnis 0, und E bleibt unverändert.

---

## Implementation Notes

*Aus ADR-0001 und der Formel `rund_div`:*

- `rund_div(p, d) = trunc(p / d) + vorzeichen(p) · vorzeichen(d) · [2 · |p − trunc(p / d) · d| ≥ |d|]`; Halbe runden von null weg.
- `fest_mul(a, b) = rund_div(a · b, skala)`, `fest_div(a, b) = rund_div(a · skala, b)`. Vor der Multiplikation gilt die Prüfung |a| ≤ (2^63−1) / |b|; a oder b gleich 0 ergibt 0 ohne Zähler.
- Der Fehlerzähler liegt im Zustand (Abschnitt des Kerns), nicht in einer statischen Variable. Die Funktionen bekommen ihn injiziert (Zähler-Objekt), damit Forks eigenständig zählen.
- Grenzwerte wie 2^63−1 stehen als benannte Konstanten, nicht als Magic Numbers; `skala` kommt vom aufrufenden System aus den Regeldaten.

---

## Out of Scope

- Story 021: Scan, der Fließkomma im Quelltext findet
- Story 014: Der Zähler E als Teil der Prüfsumme

---

## Files

- `src/kern/festkomma.gd`
- `src/kern/fehlerzaehler.gd`
- `tests/unit/simulationskern/simulationskern_festkomma_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_festkomma_test.gd` — must exist and pass

**Status**: [x] Created, 17 Tests, bestanden

---

## Dependencies

- Depends on: None
- Unlocks: `story-013-spielzeit-und-zielzeit.md`, `story-014-pruefsumme.md`, `story-015-besitzer-quelle-und-eingriffs-id.md`, `story-022-planungsformeln.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: alle Kriterien bestanden, keine zurückgestellt
**Deviations**: Advisory: `fest_div` sättigt, sobald |a · skala| über 2^63−1 liegt, auch wenn das Ergebnis nach der Division passen würde; ADR und GDD sagen nur `rund_div(a · skala, b)`, die Story-Notiz nennt die Vorprüfung nur für `fest_mul`.
**Test Evidence**: `tests/unit/simulationskern/simulationskern_festkomma_test.gd` (17 Tests, bestanden); Suite `bash tools/ci/run-tests.sh` Exit 0, 297 Tests
**Reviewed by**: self, no independent review (/code-review manuell durchgeführt: APPROVED WITH SUGGESTIONS)

## Calls beyond the design
- `fest_div` zählt auch bei `skala = 0` als Fehler und gibt 0 (`festkomma.gd`); die Story nennt nur `b = 0`. · kept 2026-12-13
- `fest_mul` mit `skala = 0` zählt über `rund_div` einen Fehler (`festkomma.gd`). · kept 2026-12-13
