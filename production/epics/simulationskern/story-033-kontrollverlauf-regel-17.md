# Story 033: Kontrollverlauf nach Regel 17

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 17 und 19)
**Requirement**: `TR-kern-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Ergebnis eines Eingriffs ist die Differenz eines Werts zwischen Hauptverlauf und einem Kontrollverlauf, der genau diesen Eingriff weglässt, mit gleichem Seed. Der Kern spielt den Kontrollverlauf selbst ab: KI-Kommandos entstehen neu und reagieren auf das Fehlen des Eingriffs, Spielerkommandos kommen aus dem Log; in jeder Sekunde laufen zuerst die KI-Kommandos, dann die Spielerkommandos in Log-Reihenfolge.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3 und 4); ADR-0006: Prognose- und Nachweis-Pipeline (§3)
**ADR Decision Summary**: Kontrollverläufe laufen aus einem Fork ab Zwischenstand und rechnen mit dem Welt-Seed; der Kern setzt die `HaltMarke` und ruft `NachweisPort.kontrolle_am_halt`. Ein Fork ruft den Nachweis nie selbst.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. **Befund K1:** Die geloggten Spielerkommandos tragen die Art als Namen; der Kontrollverlauf liest sie so.

**Control Manifest Rules (this layer)**:
- Required: Kontrollverläufe ziehen mit dem Welt-Seed; sie laufen nacheinander, der älteste zuerst
- Required: Der Kontrollverlauf zählt eigene Log-Indizes: erst KI-Kommandos, dann Spielerkommandos
- Forbidden: Kontrollverläufe parallel rechnen; ein Fork ruft den `NachweisPort`

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-35** GIVEN Eingriff X, ein KI-Stub, der auf X reagiert, und ein geloggtes Kommando, das ohne X ungültig ist, WHEN der Kontrollverlauf vom Zwischenstand bis zum Fensterende nach Regel 17 rechnet, THEN weichen seine KI-Kommandos vom Log ab, das Kommando wird abgelehnt, E bleibt unverändert, und das Ergebnis ist Haupt minus Kontrolle.
- [ ] **AC-36** GIVEN Sekunde t mit neu berechneten KI-Kommandos und einem geloggten Spielerkommando, WHEN ein Kontrollverlauf t rechnet, THEN laufen die KI-Kommandos zuerst und das Spielerkommando danach, unabhängig von der Anzahl der KI-Kommandos.

---

## Implementation Notes

- Ein im Kontrollverlauf ungültiges geloggtes Kommando wird dort abgelehnt, E bleibt gleich, die Wirkung fließt in das Ergebnis ein.
- Der Test legt `NachweisPort` als konkreten Test-Nachweis an (kein `mock()` auf der Basisklasse) und prüft, dass `kontrolle_am_halt` mit dem Register des Forks aufgerufen wird.
- Der Zwischenstand selbst entsteht in Story 038; hier genügt ein Fork vom Hauptverlauf zu einem festen Zeitpunkt.

---

## Out of Scope

- Story 034: stabile Kennungen im Kontrollverlauf
- Story 035: Kontingente, Rest
- Story 036: Versuche und Abbruch

---

## Files

- `src/kern/kontrollverlauf.gd`
- `tests/support/testsysteme/test_nachweis.gd`
- `tests/integration/simulationskern/simulationskern_kontrollverlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_kontrollverlauf_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-011-testsysteme-und-ki-stub.md`, `story-018-kommando-log-und-annahme.md`, `story-026-fork-tiefe-kopie.md`
- Unlocks: `story-034-kennungen-im-kontrollverlauf.md`, `story-035-kontingente-ergebnis-und-rest.md`, `story-036-zwischenstaende-und-versuche.md`, `story-037-besuch-und-fenster.md`, `story-039-rangfolge-der-rechenarbeit.md`
