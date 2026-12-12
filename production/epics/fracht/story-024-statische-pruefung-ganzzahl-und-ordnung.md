# Story 024: Statische Prüfung: Ganzzahl, `ab_div` und Ordnung

> **Epic**: Fracht und Nachfrage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 12; AC-44, AC-72)
**Requirement**: `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut den Skript-Test, der den Quelltext von Fracht und Nachfrage prüft: kein `float`, keine Fließkomma-Literale, kein `/` auf Ganzzahlen außerhalb von `rund_div` und `ab_div`, `ab_div` nur an den drei benannten Stellen, Iteration über Ladungen, Häfen und Linien nur über nach Kennung geordnete Listen. Zusätzlich prüft sie die Rechentabelle von `ab_div` und `rund_div`.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§4 Fließkomma-Scan); ADR-0001: Simulationskern (Ganzzahl-Pflicht)
**ADR Decision Summary**: Ein statischer Scan sichert das Fließkomma-Verbot im Kern und in den Fachsystemen; Tests bleiben deterministisch und unabhängig.
**ADR Version**: ADR-0008 2026-12-07 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Scan liest die GDScript-Quelldateien als Text; Wahl zwischen eigenem Skript und Wiederverwendung des Scans aus Epic `simulationskern` ist beim Start zu klären.

**Control Manifest Rules (this layer)**:
- Required: Scan als Teil der CI; Ausnahmen nur über ausdrücklich benannte Stellen
- Forbidden: Ausnahmelisten ohne Begründung
- Guardrail: Scan darf nicht still nichts prüfen: findet er keine Quelldatei, schlägt der Test fehl

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [ ] **AC-44** GIVEN eine Implementierung, WHEN der Quelltext von Fracht und Nachfrage geprüft wird, THEN enthält er keinen Typ `float`, keine Fließkomma-Literale und keinen `/`-Operator auf Ganzzahlen außerhalb von `rund_div` und `ab_div`, `ab_div` wird nur an den drei im GDD genannten Stellen aufgerufen, und jede Iteration über Ladungen, Häfen oder Linien läuft über nach Kennung geordnete Listen.
- [ ] **AC-72** GIVEN `ab_div` und `rund_div`, WHEN sie die Tabelle rechnen, THEN gilt sie (`ab_div(T + 43 199, 86400)` 20 765; `ab_div(T + 86 399, 86400)` 20 765; `ab_div(T + 86 400, 86400)` 20 766; `ab_div(119, 120)` 0; `ab_div(60 − 10, 10) + 1` 6; `rund_div(10 + 60, 2)` 35; `rund_div(10 + 25, 2)` 18).
- [ ] Der Scan prüft mindestens eine Datei in `src/systeme/fracht/` und schlägt fehl, wenn keine gefunden wird; ein absichtlich eingefügtes `float` in einer Probe-Datei lässt ihn fehlschlagen.

---

## Implementation Notes

- Die drei `ab_div`-Stellen: Spieltag aus Sekunden (`anziehung`), Zahl der Stufen (`menge`) und Frachtpunkte der Karte (Presentation, nicht in diesem Epic).
- Das Ergebnis des Fehlschlag-Nachweises (Probe-Datei) gehört in den Testbericht der Story.

---

## Out of Scope

- Der Scan aller anderen Fachsysteme (Epic `simulationskern`)

---

## Files

- `tests/unit/fracht/fracht_ganzzahl_scan_test.gd`
- `tests/unit/fracht/fracht_ab_div_rund_div_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_ganzzahl_scan_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-007-formel-menge-und-deckel.md`, `production/epics/fracht/story-009-formel-anziehung-und-welle.md`, `production/epics/fracht/story-014-wegplan-rechnung.md`
- Unlocks: None
