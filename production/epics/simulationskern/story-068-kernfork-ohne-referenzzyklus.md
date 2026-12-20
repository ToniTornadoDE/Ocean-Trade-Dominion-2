# Story 068: Ein `KernFork` wird freigegeben, sobald niemand ihn mehr hält

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (etwa ein halber Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (Kern-Fix umgesetzt; AC-2 verschoben)

## Context

**GDD**: `design/gdd/simulationskern.md` (Forks), `design/gdd/prognose.md` (Lauf und Abschluss geben ihre Forks frei)
**Requirement**: `TR-kern-*` zu Forks (bei `/story-readiness` aus `docs/architecture/tr-registry.yaml` nachtragen)
**ADR Governing Implementation**: ADR-0006 (Forks der Prognose), ADR-0005 (Systeme im Fork)
**Engine**: Godot 4.7.2 | **Risk**: LOW

Befund aus prognose/013 (Bahn E3, 2026-12-20): Ein frischer `kern.fork()` ohne weiteren Halter ist nach `f = null` nicht frei; ein `WeakRef` auf ihn bleibt gültig. Vermutete Ursache in `src/kern/kern_fork.gd` `erzeugen`: `fork.lesesichten = ForkLesesicht.new(fork)` und die an den Fork gebundenen Callables (`system.call(&"zufall_setzen", fork.ziehen)`) bilden einen RefCounted-Zyklus zwischen Fork, Lesesicht und Systemen. Folge: Jeder Prognose-Lauf und jeder Abschluss hinterlässt seine Forks im Speicher (Leck je Lauf), und prognose/013 AC-1 „Forks freigegeben“ ist nur über die Prognose-Sicht belegt.

## Acceptance Criteria

- [x] AC-1: Ein Fork aus `kern.fork()` ist nach dem Lösen aller äußeren Verweise frei (`WeakRef.get_ref() == null`); Test mit echtem Kern.
- [ ] AC-2 (verschoben nach `production/epics/prognose/story-022-forks-eines-laufs-freigeben.md`: Halter in `Prognose.Lauf`/Adapter/Wert-Quellen, siehe Completion Notes): Nach Annahme eines Kandidaten sind die Forks der übrigen Kandidaten frei, nach dem Ende des Abschlusses auch dessen Forks (prognose/013 AC-1 per `WeakRef` belegt).
- [x] AC-3: Verhalten und Determinismus der Forks bleiben gleich (bestehende Fork- und Prognose-Suiten grün).

## Implementation Notes

Zyklus auflösen, entweder über schwache Rückverweise (`ForkLesesicht` hält den Fork per `WeakRef` oder als Methoden-Callable ohne starke Referenz) oder über ein ausdrückliches `KernFork.freigeben()`, das Lesesicht und Zufallsquellen löst und das die Prognose beim Verwerfen eines Laufs und beim Ende eines Abschlusses ruft. Die erste Variante ist vorzuziehen, weil sie keinen Aufruf vergessen lässt. `src/kern` bleibt frei von Node, Time, OS, Engine und JavaScriptBridge.

## Files

- `src/kern/kern_fork.gd` (`ForkLesesicht` steckt dort; es gibt kein `fork_lesesicht.gd`)
- `tests/integration/simulationskern/kern_fork_freigabe_test.gd` (neu)
- `tests/integration/prognose/prognose_abschluss_test.gd`: unverändert; die Umstellung gehört zu AC-2 (verschoben)

## Dependencies

- Depends on: `production/epics/prognose/story-013-abschluss-beim-bestaetigen.md`

## Completion Notes

**Ursache (belegt):** Die innere Klasse `ForkLesesicht` hielt den Fork stark (`_fork`), und `fork.lesesichten` hielt die Lesesicht: ein RefCounted-Zyklus. Mit dem alten `kern_fork.gd` ist `test_ac1_frischer_fork_ist_nach_dem_loesen_frei` rot, mit dem Fix grün. Die gebundenen Zufallsquellen (`fork.ziehen`, `fork.zufall_rein`) sind nicht die Ursache: Ein Methoden-Callable hält nur die Objekt-ID (Test mit echter `Fracht` grün).

**Fix:** `ForkLesesicht._init(spielzeit, log, register)` hält die Teile des Forks statt des Forks. Kein `freigeben()` nötig.

**Tests:** `tests/integration/simulationskern/kern_fork_freigabe_test.gd` (5 Tests: frischer Fork, benutzter Fork, Fork eines Forks, Lesesicht überlebt Fork, gebundene Zufallsquellen). Suiten: `tests/unit/simulationskern` 433 grün (inkl. Architektur-Scan), `tests/integration/simulationskern` 364 grün.

**Fallstrick:** Ein `assert_object(fork)` vor dem `WeakRef`-Check hält selbst eine Referenz und täuscht ein Leck vor.

**AC-2 verschoben (Befund):** Mit echtem Kern werden `kern.fork()`-Forks frei (Sonden: ohne Kommando, mit `kommando_senden`, mit `bis`: jeweils frei). Die Forks eines Prognose-Laufs bleiben dagegen am Leben, auch nach `lauf_verwerfen`: Nach `bild()` ohne Messung wird der `Lauf` frei, die Forks nicht (4 von 4 leben); nach Messung (`erreicht >= 1`) bleibt auch der `Lauf` selbst am Leben. Nach der Annahme eines Kandidaten leben alle 4 statt 2. Der Halter liegt also in der Prognose, nicht im Kern. Verdächtig: `Lauf.brennpunkte`/`kandidaten_brennpunkte` (Adapter aus `_fork_fabrik`) und die Wert-Quellen (`quelle_fabrik`). Nicht eingegrenzt.

**Fremd rot (nicht von 068):** `tests/integration/prognose/prognose_lauf_reihum_test.gd` (3 Fälle) ist auch mit dem alten `kern_fork.gd` rot; `prognose_messwert_fork_test.gd` (1 Fall) gehört zu prognose/020 (in Arbeit).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review APPROVE (ADVISORY: Rot-Lauf nur für Test 1 belegt, privater Zugriff in Test 5); Aufrufer von ForkLesesicht geprüft (keine weiteren), Fracht hat beide Zufallsmethoden. Kern-Suiten vom Koordinator: unit 433, integration 364 Fälle grün. AC-2 verschoben in eine Prognose-Story (Halter in Prognose.Lauf/Adapter/Wert-Quellen).
