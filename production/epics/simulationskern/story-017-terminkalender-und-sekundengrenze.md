# Story 017: Terminkalender-Lauf und Sekundengrenze

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] **AC-03** GIVEN ein Testsystem plant Ereignisse bei t1 und t2, WHEN die Uhr über beide läuft, THEN feuern sie genau bei t1 und t2, und dazwischen bleiben alle Systemabschnitte wortgleich.
- [x] **AC-06** GIVEN `ereignisse_je_sekunde_max` + 2 Ereignisse in Sekunde t und zwei Kommandos, WHEN t abgearbeitet wird, THEN laufen genau die Höchstzahl Ereignisse und beide Kommandos in t, zwei Ereignisse wandern mit unveränderter Phase, Quelle und Nummer nach t + 1, und E steigt um 2.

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
- `tests/fixtures/simulationskern/kern_regeln.json` (Klasse-A-Stand-in für `ereignisse_je_sekunde_max`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_terminkalender_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests grün

---

## Dependencies

- Depends on: `story-011-testsysteme-und-ki-stub.md`, `story-013-spielzeit-und-zielzeit.md`, `story-016-ereignisschluessel-und-warteschlange.md`
- Unlocks: `story-018-kommando-log-und-annahme.md`, `story-023-nachholen-in-scheiben.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 2/2 passing (AC-03: `test_ereignisse_feuern_genau_bei_t1_und_t2_und_dazwischen_bleibt_alles_gleich`; AC-06: `test_hoechstzahl_plus_zwei_und_zwei_kommandos_verschiebt_genau_zwei`, `test_verschobene_ereignisse_laufen_in_t_plus_1_und_e_bleibt`, `test_kommandos_zaehlen_nicht_zur_hoechstzahl`)
**Deviations**: None. Advisory: (1) Die Phase wird in `EreignisLauf` mit `schluessel.hoch & 255` gelesen, `EreignisSchluessel` hat keinen Zugriff dafür (Datei gehört Story 016). (2) Scheitert das Neuplanen eines verschobenen Ereignisses (Zeit über 2^33−1), geht das Ereignis verloren; E zählt es über `planen`. (3) Der Sekundenzähler (`sekunde_zaehler`, `ereignisse_in_sekunde`) liegt im Lauf; sein Zustandsabschnitt und die Prüfsumme folgen in einer späteren Story. (4) ADR-0001-Nachtrag V4 steht aus; die Story folgt Story-Text und GDD.
**Test Evidence**: tests/unit/simulationskern/simulationskern_terminkalender_test.gd (10 Tests; Suite 2026-12-13: Exit 0, 576 Tests)
**Reviewed by**: self, no independent review (`/code-review` und `/story-done` nach SKILL.md als Kernphasen ausgeführt, ohne Helfer-Agent)
**Open**: Anbindung des Laufs an `kern.gd` (Story 018/023); Test, dass ein Folgeereignis eines Kommandos bei t abgelehnt wird (heute nur über die Schlüsselordnung der Warteschlange abgedeckt, Story 016).

## Calls beyond the design
- `EreignisLauf` ist eine eigene Klasse; `kern.gd` bleibt unberührt (`src/kern/ereignis_lauf.gd`) · kept 2026-12-13
- Höchstzahl kommt als Konstruktorparameter; der Test liest 7000 aus `tests/fixtures/simulationskern/kern_regeln.json`, bis die Regeldaten (weltdaten) bestehen · kept 2026-12-13
- Die Zielzeit ist inklusiv: Ereignisse mit Zeit gleich Zielzeit laufen (`bis`) · kept 2026-12-13
- Ein Eintrag mit Zeit unter der Spielzeit läuft in der aktuellen Sekunde und zählt dort mit · kept 2026-12-13
- Ereignis oder Kommando ohne besitzendes System: verworfen, E+1 · kept 2026-12-13
- `abschluss_nach_aufruf()` aller Systeme in Systemordnung nach jedem gelaufenen Ereignis und Kommando · kept 2026-12-13
- Kommandos werden über `kommando_einreihen(kommando, log_index)` mit Phase 255, Quelle 0 eingereiht; Annahme und Log bleiben Story 018 · kept 2026-12-13
