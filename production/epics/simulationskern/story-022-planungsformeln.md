# Story 022: Planungsformeln der Klasse B

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Formeln, Klasse B: Planungsformeln)
**Requirement**: `TR-kern-008`, `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Klasse-B-Formeln planen Rechenzeit und Speicher: `scheiben_budget`, `scheiben_anzahl`, `q_ns`, `nachhol_rechenzeit`, `ereignis_puffer`, `nachhol_wandzeit`, `nachhol_tempo`, `kontroll_rechenzeit`, `prognose_rechenzeit`. Ihre Ergebnisse dürfen den Zustand nie beeinflussen. Diese Story baut die reinen Funktionen.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3)
**ADR Decision Summary**: Alle `*_us`-Budgets sind Wanduhr-Mikrosekunden des Hauptthreads, gemessen über `ScheibenPort.messen_us()`; die Planung ist Klasse B und hat keinen Einfluss auf die Prüfsumme.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Rein ganzzahlig, keine Fließkommaformel, auch nicht für Planung. Kein `Dictionary`-Durchlauf. Berichtigt 2026-12-13: Die Planungsformeln runden nicht mit `rund_div` und nutzen kein `fest_mul`. Sie rechnen mit abschneidender Ganzzahldivision auf nicht negativen Eingaben; nur `scheiben_anzahl` rundet auf (`(rechenzeit + budget − 1) / budget`, GDD `⌈…⌉`), und `q_ns` deckelt mit `min`. So steht es in `src/kern/planung.gd` (Kopfkommentar Zeilen 11–12), und in `planung.gd` trifft `grep rund_div` nur diesen Kommentar (definiert ist `rund_div` in `src/kern/festkomma.gd`). Grundlage sind die Formeln und Beispiele der GDD unter „Klasse B: Planungsformeln, nicht im Zustand“ (`design/gdd/simulationskern.md`): `q_ns` 11566 bei 2880/347 und `prognose_rechenzeit` 93332 verlangen Abschneiden, `rund_div` ergäbe 11567 und 93333.

**Control Manifest Rules (this layer)**:
- Required: Klasse-B-Ergebnisse beeinflussen nie den Zustand
- Required: Benannte Schwellen kommen aus der Klasse-B-Datei, nie als Konstante im Test
- Guardrail: Kern, Nachholen 48 h gemessen 414 ms; die gültige Zahl liefert Prüfpunkt A

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-27** GIVEN die Eingaben aus der Fixture, WHEN die Planungsformeln rechnen, THEN gilt: `scheiben_budget` 8667, bei `render_us` = 30000 `budget_min_us`; `scheiben_anzahl` 0 bei Abwesenheit 0, 1 bei Rechenzeit 0, 231 bei 1999987/8667; `q_ns` 11566 bei 2880/347, 10^9 am Deckel; `nachhol_rechenzeit` 1999987; `ereignis_puffer` 0 beim Überspringen, 5760 bei 48 Stunden, `puffer_max` bei 90 Tagen.
- [x] **AC-28** GIVEN die Eingaben aus der Fixture, WHEN das Planungsmodell rechnet, THEN ist `nachhol_wandzeit` 3850077, `nachhol_tempo` 44929, `kontroll_rechenzeit` 8039948 bei k = 3 und 0 bei k = 0, `prognose_rechenzeit` 93332.

---

## Implementation Notes

- Lies die Formeln in „Klasse B: Planungsformeln, nicht im Zustand“ (GDD Zeilen 246 bis 385) und halte jede Eingabe der Beispiele als Fixture fest; die erwarteten Werte stehen oben.
- Das Budget des Hosts (`HostScheiben.budget_us()`) rechnet dieselbe Formel mit Bildkosten; der Host-Epic nutzt diese Funktionen und baut sie nicht neu.
- `budget_min_us`, `budget_max_us`, `reserve_us`, `puffer_max` kommen aus Klasse B.

---

## Out of Scope

- Story 023: Scheiben im Lauf
- Host-Epic: Überzugsregel und Medianbildung

---

## Files

- `src/kern/planung.gd`
- `tests/fixtures/simulationskern/planung_eingaben.json`
- `tests/unit/simulationskern/simulationskern_planungsformeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_planungsformeln_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests grün

---

## Dependencies

- Depends on: `story-002-festkomma-arithmetik.md`, `story-005-ports-uhr-scheibe-speicher.md`
- Unlocks: `story-023-nachholen-in-scheiben.md`, `story-035-kontingente-ergebnis-und-rest.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 2/2 passing (AC-27, AC-28), nichts zurückgestellt
**Deviations**: Engine Notes verlangen `rund_div`; die Beispiele der GDD (`prognose_rechenzeit` 93332, `q_ns` 11566) verlangen abschneidende Division. Umgesetzt ist Abschneiden, siehe Kopfkommentar in `planung.gd`. Eine Klasse-B-Datei gibt es noch nicht; `Planung` nimmt deren Werte als Parameter, die Fixture hält die Beispielwerte.
**Test Evidence**: `tests/unit/simulationskern/simulationskern_planungsformeln_test.gd` (10 Tests, Suite 363/363 grün)
**Reviewed by**: lead-programmer (/code-review und /story-done nachgeholt nach SKILL.md am 2026-12-13; review_gate skill-gates=skip, kein Engine-Helfer und kein QL-TEST-COVERAGE gestartet). Befund CODE-REVIEW: APPROVED WITH SUGGESTIONS.
**Review `rund_div` gegen Abschneiden**: Abschneiden ist richtig. AC-27 fordert `q_ns` 11566 bei 2880/347 (2880·347·1000/86400 = 11566,67; `rund_div` ergäbe 11567), AC-28 fordert `prognose_rechenzeit` 93332 (GDD Zeile "Example": 10000 + 83332; `rund_div` ergäbe 93333). Die GDD-Formeln der Klasse B nennen `⌈…⌉` nur bei `scheiben_anzahl` und "abgeschnitten" beim Deckel; sonst rechnen sie abschneidend. Die Engine Notes ("mit `rund_div`") widersprechen den AC-Werten, die AC gewinnen. Die Ergebnisse sind Klasse B und gehen nie in den Zustand, ein Rundungsunterschied ist also nie ein Determinismusrisiko. ADVISORY: Engine Notes der Story sind zu berichtigen ("abschneidende Ganzzahldivision, kein `rund_div`"); `planung.gd:11-12` dokumentiert es bereits. Die Kopfzeilen-ACs standen auf `[ ]`, obwohl 10 Tests grün sind; jetzt `[x]`.

## Calls beyond the design
- Abschneidende Ganzzahldivision statt `rund_div` in allen Planungsformeln (`src/kern/planung.gd`) · kept 2026-12-13
- Planungswerte als Parameter statt Lesen einer Datei; kein Anschluss an `kern.gd` (`src/kern/planung.gd`) · kept 2026-12-13
- `kontroll_rechenzeit` nimmt `fenster_s` als `Array[int]` der Länge l; fehlende Einträge zählen 0 (`src/kern/planung.gd`) · kept 2026-12-13
