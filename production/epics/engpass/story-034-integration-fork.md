# Story 034: Integration: Fork mit `grundsatz_setzen` und `kai_kaufen`

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] **AC-32** GIVEN `EG` an Tag 12, WHEN ein Fork `grundsatz_setzen` und `kai_kaufen` ausführt und 5 Tage rechnet, THEN bleiben P, `engpass` und `kasse` des Hauptverlaufs unverändert, und der Fork startet mit bitgleicher Kopie.

---

## Implementation Notes

- Fork-Aufbau: `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`. `kai_kaufen` und `kasse` nutzen die Teilwirkung und das Wirtschaft-Double, solange Epics `investitionen` und `wirtschaft` ohne Stories sind.

---

## Out of Scope

- Epic `investitionen`: `kai_kaufen`

---

## Files

- `tests/integration/engpass/engpass_fork_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_fork_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-033-integration-speichern-laden-nachholen.md`, `production/epics/engpass/story-012-kais-setzen-wirkung.md`, `production/epics/engpass/story-016-grundsatz-setzen-wirkung.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`
- Unlocks: None
