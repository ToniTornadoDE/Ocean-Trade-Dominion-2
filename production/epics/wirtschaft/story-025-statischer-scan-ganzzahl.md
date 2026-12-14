# Story 025: Statischer Scan: kein Fließkomma, Division nur über `rund_div` und `ab_div`

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 2; Formulas; AC-42)
**Requirement**: `TR-wirtschaft-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Prüftest durchsucht den Quelltext von Wirtschaft unter `src/systeme/wirtschaft/` und belegt, dass es kein Fließkomma gibt, dass `/` nur innerhalb von `rund_div` und `ab_div` steht und dass `ab_div` genau zwei Aufrufstellen hat. Der allgemeine Architektur-Scan des Kerns (Story 021 des Epics `simulationskern`) prüft die Grenzen zwischen Fachsystemen; dieser Scan prüft die Ganzzahlregel von Wirtschaft.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Festkomma); ADR-0005: Fachsystem-Modulvertrag (§8 Scan-Test)
**ADR Decision Summary**: Alle Rechnung ist ganzzahlig und bitgleich; ein Scan-Test unter `tests/unit/` prüft Regeln, die der Compiler nicht erzwingt.
**ADR Version**: ADR-0001 2026-12-11 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Scan liest `src/` als Text über `FileAccess` im Test; Wirtschaft selbst nutzt kein `OS`, `Time` oder `FileAccess`.

**Control Manifest Rules (this layer)**:
- Required: Scan-Test je Regel, die nur Text prüfen kann
- Forbidden: Fließkomma in Fachsystemen
- Guardrail: Ein Scan, der nie fehlschlagen kann, ist kein Test; der Test enthält einen Fall mit absichtlichem Verstoß

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`, AC-42:*

- [x] **AC-42** GIVEN den Quelltext von Wirtschaft unter `src/systeme/wirtschaft/`, WHEN der Prüftest ihn durchsucht, THEN gibt es kein `float`, kein Fließkomma-Literal und keine Fließkomma-Funktion; `/` steht nur innerhalb von `rund_div` und `ab_div`; `ab_div` hat genau 2 Aufrufstellen: den Stichtags-Index und `periode_nr`.
- [x] GIVEN eine Textprobe mit einem Fließkomma-Literal, einem freien `/` und einem dritten `ab_div`-Aufruf, WHEN der Scan sie liest, THEN meldet er je einen Verstoß (der Scan ist gegen einen Verstoß geprüft).

---

## Implementation Notes

- Der Scan geht über alle `.gd`-Dateien des Ordners, nicht über eine Liste, damit neue Dateien nicht außerhalb der Prüfung entstehen.
- Kommentare und Zeichenketten sind auszunehmen; die Probe prüft, dass `/` in einem Kommentar nicht zählt.
- Die zwei Aufrufstellen von `ab_div` sind in `wirtschaft_formeln.gd` (Story 003); der Test nennt sie.

---

## Out of Scope

- Epic `simulationskern`, Story 021: Architektur-Scan zwischen Fachsystemen

---

## Files

- `tests/unit/wirtschaft/wirtschaft_scan_ganzzahl_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_scan_ganzzahl_test.gd` — must exist and pass

**Status**: [x] Created, passes (6 Tests)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-003-formeln-erloes-stichtagsindex-periodennummer.md`, `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 2/2 passing (keine zurückgestellt)
**Deviations**: None
**Test Evidence**: `tests/unit/wirtschaft/wirtschaft_scan_ganzzahl_test.gd` (6 Tests, Suite 2845 Tests, Exit 0)
**Reviewed by**: self, no independent review (Phasen aus /code-review gelesen und selbst ausgeführt; Engine-Helferagent nicht gestartet)

- AC-42: `test_wirtschaft_quelltext_hat_kein_fliesskomma_und_keine_freie_division`, `test_ab_div_hat_genau_zwei_aufrufstellen_stichtagsindex_und_periode_nr` (`naechster_stichtag`, `periode_nr` in `wirtschaft_formeln.gd`).
- Probe-AC: `test_probe_meldet_je_einen_verstoss`, `test_probe_meldet_float_und_fliesskomma_funktion`, `test_probe_ignoriert_kommentare_zeichenketten_und_div_funktionen`, `test_probe_ignoriert_mehrzeilige_zeichenkette`.
- Rot belegt: Wegwerfdatei `src/systeme/wirtschaft/zz_verstoss_probe.gd` (float, 1.5, `/`) ließ den Scan mit Exit 100 fehlschlagen; Datei danach gelöscht.

## Calls beyond the design
- Scan geht rekursiv über `src/systeme/wirtschaft/` inkl. `api/`; verlangt mindestens 10 Dateien und `wirtschaft_formeln.gd` als Gegenprobe gegen einen leeren Scan · kept 2026-12-15
- Verbotene Fließkomma-Funktionen als feste Liste im Test (floor, ceil, round, sqrt, pow, lerp, ...Varianten) · kept 2026-12-15
- `/` ist nur in Funktionen namens `rund_div`/`ab_div` erlaubt (heute keine im Ordner; sie liegen in `src/kern/festkomma.gd`) · kept 2026-12-15
