# Story 012: Standardszenario `SZ` als Fixture

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria, Einleitung: `SZ` ist das Standardszenario mit festem Seed, Regeldaten `R1`, festem Kommando-Log, Fake-Uhr, Testsystemen und KI-Stub)
**Requirement**: `TR-kern-001`, `TR-kern-015` (der Welt-Seed kommt in Tests aus der Fixture)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Integrationstests (Stories 023 und folgende) laufen auf `SZ`. Diese Story legt die Daten und einen Aufbauhelfer an: Seed, Regeldaten `R1`, ein festes Kommando-Log, eine Fake-Uhr-Zeitleiste und die Testsysteme. Sie ist ein Daten- und Hilfsmodul ohne neue Spiellogik.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§2 Verzeichnisse, §3, §4); Regeldaten: ADR-0004
**ADR Decision Summary**: Fixtures liegen in `tests/fixtures/<system>/`, Testhilfen in `tests/support/`. Der Welt-Seed kommt in Tests aus der Fixture; Schwellen liest ein Test aus der Klasse-B-Datei.
**ADR Version**: 2026-12-07 (ADR-0008), 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zahlenwerte in Daten stehen als JSON-Strings und laufen durch `Ganzzahl.lesen` (ADR-0004 §2); keine rohen JSON-Zahlen für Seed oder Prüfsumme (Godot liest JSON-Zahlen als Float).

**Control Manifest Rules (this layer)**:
- Required: Jeder Zahlenwert in Daten steht als JSON-String nach der Grammatik `zahl`
- Required: Test-Fixtures nutzen Konstantendateien oder Fabrikfunktionen
- Forbidden: Seed oder Prüfsumme als JSON-Zahl

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md` (Einleitung der Acceptance Criteria); ein eigenes AC gibt es nicht:*

- [ ] Eine Fabrik `sz_bauen()` liefert einen Kern mit festem Seed, Regeldaten `R1`, Fake-Uhr, Fake-Scheibe, Fake-Speicher, Testsystemen und KI-Stub.
- [ ] Das feste Kommando-Log und die Zeitleiste liegen als Datei in `tests/fixtures/simulationskern/`; zweimal gebaut ergeben sie dieselbe Prüfsumme (sobald Story 014 vorliegt).
- [ ] `R2` (eine Variante von `R1` mit geänderter Phase) und eine Klasse-B-Datei mit geänderten Werten liegen ebenfalls als Fixture vor.

---

## Implementation Notes

- Regeldaten `R1` muss das Weltdaten-Epic liefern können (`Regeldaten`-Objekt, ADR-0004 §4). Bis dahin genügt ein kleiner von Hand geschriebener Satz derselben Form; ersetze ihn, sobald der Lader steht (offener Punkt).
- Nenne in der Fixture-Datei die Quelle jedes Werts (GDD-Zeile oder ADR-Abschnitt), damit ein Prüfer sie nachvollziehen kann.

---

## Out of Scope

- Weltdaten-Epic: der Lader und die echte Welt
- Alle Tests, die `SZ` nutzen

---

## Files

- `tests/fixtures/simulationskern/sz_seed.json`, `sz_kommando_log.json`, `sz_zeitleiste.json`, `regeldaten_r1.json`, `regeldaten_r2.json`, `vorgaben_geaendert.json`
- `tests/support/sz_fabrik.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: smoke check pass (`production/qa/smoke-*.md`)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-011-testsysteme-und-ki-stub.md`; fachlich auch `production/epics/weltdaten/EPIC.md` (Lader für `R1`)
- Unlocks: `story-023-nachholen-in-scheiben.md`, `story-043-golden-run.md`
