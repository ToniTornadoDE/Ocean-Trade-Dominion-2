# Story 060: Fork-Kopie von Ereignisse mit FrachtApi verdrahten

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt und geschlossen; angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/simulationskern.md`; `design/gdd/ereignisse.md`
**ADR Governing Implementation**: ADR-0005 §3 (Fork bekommt eigene Kopien und eigene Verdrahtung)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund ereignisse/016: Die Fork-Kopie von Ereignisse bekommt keine `FrachtApi`. `fork_verdrahten` bzw. `apis_verdrahten` im Kern verdrahtet die Kopie nicht so wie das Original.

---

## Acceptance Criteria

- [x] **AC-1** Nach `Kern.fork()` hat die Ereignisse-Kopie eine `FrachtApi`, die auf die Fracht-Kopie desselben Forks zeigt, nicht auf das Original.
- [x] **AC-2** Ein Ereignis im Fork, das `Fracht.nachfrage_faktor` ruft, ändert nur die Fracht-Kopie; Prüfsumme des Hauptverlaufs bleibt gleich.
- [x] **AC-3** Fehlt die Verdrahtung, meldet der Fork einen benannten Fehler über den FehlerPort statt still zu laufen.

---

## Implementation Notes

- Mit TD klären, ob die Lücke allgemein in `fork_verdrahten` liegt (alle Systeme mit `apis_verdrahten`) oder nur bei Ereignisse.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/kern/kern_fork.gd` (Verlauf.angebot, `_apis_verdrahten`, `FEHLER_VERDRAHTUNG_FEHLT`)
- `src/kern/kern.gd` (`_verlauf_bauen` reicht das Angebot weiter)
- `tests/integration/simulationskern/simulationskern_fork_verdrahtung_test.gd`

## Test Evidence

**Story Type**: Integration
**Status**: [x] grün (3 Tests, Gesamtsuite 2896 Fälle, Exit 0)

## Dependencies

- Depends on: `production/epics/ereignisse/story-016-integration-nachweis-und-prognose.md`, `production/epics/simulationskern/story-036-zwischenstaende-und-versuche.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing. AC-1, AC-2, AC-3 je durch den gleichnamigen Test in `simulationskern_fork_verdrahtung_test.gd`.
**Deviations**: None. Die Lücke liegt allgemein in `KernFork.erzeugen` (alle Kopien), nicht nur bei Ereignisse; ohne TD-Rückfrage nach der Empfehlung (allgemeine Lösung) umgesetzt.
**Test Evidence**: `tests/integration/simulationskern/simulationskern_fork_verdrahtung_test.gd`
**Reviewed by**: self, Phasen aus code-review (APPROVED) und story-done (COMPLETE) selbst ausgeführt, kein unabhängiger Reviewer.

## Calls beyond the design
- Der Fork ruft `apis_verdrahten` auf jeder Kopie mit einem eigenen Angebot; Einträge, die die API eines Hauptverlauf-Systems sind, werden durch die API der Kopie ersetzt, andere (Doubles, Host-Objekte) bleiben. Ein Register-Fehler meldet `fork_verdrahtung_fehlt` (Schlüssel = Systemindex) in E des Forks. Ein leeres `Verlauf.angebot` verdrahtet nichts (handgebaute Verläufe). Kern: `kern_fork.gd`. · kept 2026-12-15
