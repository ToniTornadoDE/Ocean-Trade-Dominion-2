# Story 068: Ein `KernFork` wird freigegeben, sobald niemand ihn mehr hält

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (etwa ein halber Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt durch den Koordinator nach dem Review von prognose/013)

## Context

**GDD**: `design/gdd/simulationskern.md` (Forks), `design/gdd/prognose.md` (Lauf und Abschluss geben ihre Forks frei)
**Requirement**: `TR-kern-*` zu Forks (bei `/story-readiness` aus `docs/architecture/tr-registry.yaml` nachtragen)
**ADR Governing Implementation**: ADR-0006 (Forks der Prognose), ADR-0005 (Systeme im Fork)
**Engine**: Godot 4.7.2 | **Risk**: LOW

Befund aus prognose/013 (Bahn E3, 2026-12-20): Ein frischer `kern.fork()` ohne weiteren Halter ist nach `f = null` nicht frei; ein `WeakRef` auf ihn bleibt gültig. Vermutete Ursache in `src/kern/kern_fork.gd` `erzeugen`: `fork.lesesichten = ForkLesesicht.new(fork)` und die an den Fork gebundenen Callables (`system.call(&"zufall_setzen", fork.ziehen)`) bilden einen RefCounted-Zyklus zwischen Fork, Lesesicht und Systemen. Folge: Jeder Prognose-Lauf und jeder Abschluss hinterlässt seine Forks im Speicher (Leck je Lauf), und prognose/013 AC-1 „Forks freigegeben“ ist nur über die Prognose-Sicht belegt.

## Acceptance Criteria

- [ ] AC-1: Ein Fork aus `kern.fork()` ist nach dem Lösen aller äußeren Verweise frei (`WeakRef.get_ref() == null`); Test mit echtem Kern.
- [ ] AC-2: Nach Annahme eines Kandidaten sind die Forks der übrigen Kandidaten frei, nach dem Ende des Abschlusses auch dessen Forks (prognose/013 AC-1 per `WeakRef` belegt).
- [ ] AC-3: Verhalten und Determinismus der Forks bleiben gleich (bestehende Fork- und Prognose-Suiten grün).

## Implementation Notes

Zyklus auflösen, entweder über schwache Rückverweise (`ForkLesesicht` hält den Fork per `WeakRef` oder als Methoden-Callable ohne starke Referenz) oder über ein ausdrückliches `KernFork.freigeben()`, das Lesesicht und Zufallsquellen löst und das die Prognose beim Verwerfen eines Laufs und beim Ende eines Abschlusses ruft. Die erste Variante ist vorzuziehen, weil sie keinen Aufruf vergessen lässt. `src/kern` bleibt frei von Node, Time, OS, Engine und JavaScriptBridge.

## Files

- `src/kern/kern_fork.gd`, ggf. `src/kern/fork_lesesicht.gd`
- `tests/integration/simulationskern/kern_fork_freigabe_test.gd` (neu)
- `tests/integration/prognose/prognose_abschluss_test.gd` (AC-1 auf `WeakRef` umstellen)

## Dependencies

- Depends on: `production/epics/prognose/story-013-abschluss-beim-bestaetigen.md`
