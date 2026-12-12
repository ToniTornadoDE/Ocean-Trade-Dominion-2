# Story 025: Statischer Scan: kein Fließkomma, Division nur über `rund_div` und `ab_div`

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] **AC-42** GIVEN den Quelltext von Wirtschaft unter `src/systeme/wirtschaft/`, WHEN der Prüftest ihn durchsucht, THEN gibt es kein `float`, kein Fließkomma-Literal und keine Fließkomma-Funktion; `/` steht nur innerhalb von `rund_div` und `ab_div`; `ab_div` hat genau 2 Aufrufstellen: den Stichtags-Index und `periode_nr`.
- [ ] GIVEN eine Textprobe mit einem Fließkomma-Literal, einem freien `/` und einem dritten `ab_div`-Aufruf, WHEN der Scan sie liest, THEN meldet er je einen Verstoß (der Scan ist gegen einen Verstoß geprüft).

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-003-formeln-erloes-stichtagsindex-periodennummer.md`, `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`
- Unlocks: None
