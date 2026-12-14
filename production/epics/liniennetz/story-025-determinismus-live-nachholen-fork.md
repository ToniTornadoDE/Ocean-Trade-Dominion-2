# Story 025: Determinismus von `LT`: live, Nachholen, Kontrollverlauf und Fork

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Acceptance Criteria „Übergreifend“; AC-55 bis AC-57, AC-62)
**Requirement**: `TR-liniennetz-002`, `TR-liniennetz-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Mit dem Szenario `LT` aus Story 024 belegt diese Story, dass das Liniennetz bitgleich rechnet: sekundenweise live gegen Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen, ein Kontrollverlauf ohne einen Eingriff und der Fork. Sie zeigt auch, dass das System keine eigenen Ereignisse plant.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Fork, Kontrollverlauf, Rechenrangfolge); ADR-0005 §2
**ADR Decision Summary**: Der Zustand liegt vollständig unter dem Abschnittsschlüssel; ein Fork kopiert alles, und ein verworfener Fork ändert den Hauptverlauf nicht. Live und Nachholen folgen denselben Regeln.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Vergleich erfolgt über Prüfsumme P und die Bytes des Abschnitts, nicht über Objektidentität.

**Control Manifest Rules (this layer)**:
- Required: `kopieren()` unabhängig und tief; Bitgleichheit zwischen Live und Nachholen
- Forbidden: Zufall, `Time`, Reihenfolge-Abhängigkeit von Dictionaries
- Guardrail: E ist 0 in allen Verläufen

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-55** GIVEN das Szenario `LT`, WHEN es sekundenweise live und als Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen läuft, THEN sind alle P und die Bytes von `liniennetz` gleich und E ist 0.
- [ ] **AC-56** GIVEN `LT` mit einem `takt_setzen` als weggelassenem Eingriff, WHEN der Kontrollverlauf vom Zwischenstand rechnet, THEN ist `liniennetz` bitgleich zu einem Referenzlauf ohne dieses Kommando und die spätere Linie behält ihre geloggte `quelle`.
- [ ] **AC-57** GIVEN Live mit Fork, in dem `takt_setzen` und `linie_aufloesen` laufen, WHEN der Fork rechnet und verworfen wird, THEN bleiben `liniennetz`, Log und E des Hauptverlaufs unverändert; zwei Forks mit gleichem Kommando ergeben dieselben Bytes.
- [ ] **AC-62 (Rest)** GIVEN das `SR-Double` und zwei Wartende `hin`, einer `zurueck`, WHEN `takt_setzen` angenommen ist, THEN liefert `abfahrten_neu(linie, hin, 2)` 2 und `abfahrten_neu(linie, zurueck, 1)` 1 Zeit, und es entsteht kein Ereignis.

---
- [ ] **AC-B1** (Review Sprint 14, aus liniennetz/023) Der Zugriffszähler von `LiniennetzZustand` bleibt im Betrieb ein Null-Objekt: belegt in Live, Nachholen und Fork mit Prüfsumme und Kopie gleich mit und ohne `ZaehlenderZugriff` (liniennetz/023 belegt das nur für den Abschnitt und eine Kopie am Einzelfall).

## Implementation Notes

*Aus ADR-0001 und der GDD:*

- Die Story schreibt keine Produktionslogik; sie ist der Gesamttest. Findet er einen Unterschied, liegt der Fehler in Stories 003 bis 018 und wird dort behoben, nicht hier umgangen.
- Die Scheibengrenzen steuert das Testgerüst des Kerns (Nachholen in Scheiben); die Story nutzt dessen API.

---

## Out of Scope

- Story 026: Log-Wiedergabe mit entfernter Kennung und fehlendem Kauf
- Story 028: Zeit- und Budgetmessung

---

## Files

- `tests/integration/liniennetz/liniennetz_determinismus_lt_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_determinismus_lt_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-010-pruefketten-wirkungsfrei-am-kern.md`, `production/epics/liniennetz/story-016-abfahrten-neu-reihenfolge-und-sekunde.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md` (Fork, Nachholen, Kontrollverlauf)
- Unlocks: `production/epics/liniennetz/story-028-nachhol-budget-messung.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Fork, Nachholen und Kontrollverlauf liefern die Kern-Stories 026, 023 und 033. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
