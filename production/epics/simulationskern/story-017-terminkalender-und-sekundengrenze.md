# Story 017: Terminkalender-Lauf und Sekundengrenze

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 4 bis 6; Edge Cases „Höchstzahl an Ereignissen je Spielsekunde“)
**Requirement**: `TR-kern-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern arbeitet die Warteschlange ab: Der Zustand ändert sich nur durch Ereignisse und Kommandos. Dazwischen geschieht nichts. Je Spielsekunde laufen höchstens `ereignisse_je_sekunde_max` Ereignisse; überzählige wandern mit unveränderter Phase, Quelle und Nummer nach t + 1, und E steigt je Verschiebung um 1. Kommandos zählen nicht mit.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1)
**ADR Decision Summary**: Der Sekundenzähler liegt im Zustand. Es wandern die in Schlüsselreihenfolge letzten Ereignisse; das Überschreiten ist ein Fehlerfall, die CI schlägt an.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Die Höchstzahl ist ein Klasse-A-Wert (7 000, vorläufig, Spike) und wird vor dem ersten Golden-Run gemessen; der Testbau kann sie einstellen (ADR-0008 §6, Seam in der Kern-Seam-Klasse).

**Control Manifest Rules (this layer)**:
- Required: Je Spielsekunde höchstens `ereignisse_je_sekunde_max` Ereignisse; Sekundenzähler im Zustand
- Required: Das Verschieben erhöht E je Verschiebung um 1
- Forbidden: Aufruf von `Time` oder `OS` im Kern

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-03** GIVEN ein Testsystem plant Ereignisse bei t1 und t2, WHEN die Uhr über beide läuft, THEN feuern sie genau bei t1 und t2, und dazwischen bleiben alle Systemabschnitte wortgleich.
- [ ] **AC-06** GIVEN `ereignisse_je_sekunde_max` + 2 Ereignisse in Sekunde t und zwei Kommandos, WHEN t abgearbeitet wird, THEN laufen genau die Höchstzahl Ereignisse und beide Kommandos in t, zwei Ereignisse wandern mit unveränderter Phase, Quelle und Nummer nach t + 1, und E steigt um 2.

---

## Implementation Notes

- Die Schwelle liest der Test aus der Datendatei (Klasse A), nicht als Konstante im Test.
- Eine Sekunde ist abgeschlossen, wenn alle zugelassenen Ereignisse und die Kommandos dieser Sekunde gelaufen sind; Folgeereignisse eines Kommandos liegen frühestens bei t + 1.
- Das Zeitsprung-Verhalten (leere Warteschlange springt zur Zielzeit) braucht eine Grenzbehandlung: Spielzeit nur auf Ereigniszeiten oder die Zielzeit setzen.

---

## Out of Scope

- Story 018: Kommando-Annahme und Log
- Story 023: Scheibenenden und Nachholen

---

## Files

- `src/kern/ereignis_lauf.gd`
- `tests/unit/simulationskern/simulationskern_terminkalender_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_terminkalender_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-011-testsysteme-und-ki-stub.md`, `story-013-spielzeit-und-zielzeit.md`, `story-016-ereignisschluessel-und-warteschlange.md`
- Unlocks: `story-018-kommando-log-und-annahme.md`, `story-023-nachholen-in-scheiben.md`
