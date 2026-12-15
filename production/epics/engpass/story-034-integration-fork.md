# Story 034: Integration: Fork mit `grundsatz_setzen` und `kai_kaufen`

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 17, Prognose in Interactions; AC-32)
**Requirement**: `TR-engpass-006`, `TR-engpass-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Fork kopiert den ganzen Schlüssel `engpass`. `EG` an Tag 12: Ein Fork führt `grundsatz_setzen` und `kai_kaufen` aus und rechnet 5 Tage; P, `engpass` und `kasse` des Hauptverlaufs bleiben unverändert, und der Fork startet mit bitgleicher Kopie. `kai_kaufen` gehört Investitionen und Netzstile; der Test nutzt die Teilwirkung `kais_setzen`.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 4 Fork); ADR-0005 (§2)
**ADR Decision Summary**: Der Fork kopiert den Zustand tief und hat ein eigenes `LesesichtRegister`; der Hauptverlauf bleibt unberührt.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Tiefe Kopie mit `duplicate(true)`; `kopieren()` hält die Größenordnung des Spike-Forks.

**Control Manifest Rules (this layer)**:
- Required: Fork liest über das Register seines Verlaufs
- Forbidden: geteilte Referenz auf Zustandsobjekte zwischen Haupt- und Fork
- Guardrail: `kopieren()` ≈ 0,56 ms bei 442 KB

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-32** GIVEN `EG` an Tag 12, WHEN ein Fork `grundsatz_setzen` und `kai_kaufen` ausführt und 5 Tage rechnet, THEN bleiben P, `engpass` und `kasse` des Hauptverlaufs unverändert, und der Fork startet mit bitgleicher Kopie.

---

## Implementation Notes

- Fork-Aufbau: `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`. `kai_kaufen` und `kasse` nutzen die Teilwirkung und das Wirtschaft-Double, solange Epics `investitionen` und `wirtschaft` ohne Stories sind.

---

## Out of Scope

- Epic `investitionen`: `kai_kaufen`

---

## Files

- `tests/integration/engpass/engpass_fork_test.gd` (neu, 3 Tests)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_fork_test.gd` OR playtest doc

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/engpass/story-033-integration-speichern-laden-nachholen.md`, `production/epics/engpass/story-012-kais-setzen-wirkung.md`, `production/epics/engpass/story-016-grundsatz-setzen-wirkung.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 1/1 passing (AC-32)
**Deviations**: None. Der Kern fehlt wie in Stories 030 bis 033; der Fork besteht aus `kopieren()` von Fracht, Engpass und Schiffe, neu verdrahtet (eigenes Register, eigene ApiRegister, eigene Fehler-Ports, `nach_laden_ableiten` wie der Kern es am Fork aufruft). `kai_kaufen` ist die Teilwirkung `Engpass.kais_setzen`; `kasse` ist ein Zähler im Test (KASSE_START 50000, KAI_PREIS 1000) als Wirtschaft-Double.
**Test Evidence**: `tests/integration/engpass/engpass_fork_test.gd` (bitgleiche Kopie; Hauptverlauf nach 5 Fork-Tagen unverändert; Hauptverlauf danach gleich dem Lauf ohne Fork). Falsifizierung: mit `f = a` statt Kopie schlug der Test fehl.
**Reviewed by**: self, no independent review (Phasen von code-review und story-done selbst ausgeführt; kein Engine-Helfer gestartet)

## Calls beyond the design
- Fork wählt `bei_stau` = `voll_laden` und kauft an Hafen 3 einen Kai mehr; Kaufpreis und Start-Kasse sind Testwerte (`engpass_fork_test.gd`) · kept 2026-12-15 (Empfehlung)
