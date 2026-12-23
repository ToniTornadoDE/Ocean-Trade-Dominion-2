# Story 074: Zwischenstand und Fenster für Eingriffe aus der Oberfläche

> **Epic**: Simulationskern
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11 und 17, AC-20, AC-72, AC-78)
**Requirement**: keine eigene TR-ID; Lücke zwischen Host und `ZwischenstandAblauf`

Die Oberfläche sendete direkt an den `KommandoDienst`. Kein Eingriff bekam deshalb Zwischenstand, Marke und Fenster, und der Nachweis kannte `t_z` nicht. Umleiten allein reichte nicht: Im Browser antwortet das Journal immer später, und `ZwischenstandAblauf.senden` brach bei offener Antwort ab, bevor Besuch und Fenster den Eingriff erfuhren.

**ADR Governing Implementation**: ADR-0001 (Entscheidungen 2 und 3), ADR-0006 (§3)
**ADR Decision Summary**: Der Zwischenstand entsteht vor dem ersten Eingriff eines Besuchs, das Journal bestätigt vor der Wirkung. Der Journal-Eintrag trägt die Marke `zwischenstand_hier`.

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1** Ein Eingriff aus der Oberfläche hat nach später Journal-Antwort Marke, Zwischenstand und offenes Fenster zur Spielzeit des Kommandos, auch bei einem Rückstand der Spielzeit. Der Nachweis führt ihn mit diesem `t_z`.
- [x] **AC-2** Am Fensterende ist das Ergebnis ermittelt, ohne Grund „nicht ermittelt“.
- [x] **AC-3** Nach dem Neuladen ohne neuen Platz entsteht der Zwischenstand aus der Marke neu, und das Ergebnis gleicht dem Lauf ohne Neuladen.
- [x] **AC-4** Scheitert das Sichern, entsteht weder Zwischenstand noch Fenster, und der Besuch hat keinen Eingriff.

---

## Implementation Notes

- `KommandoDienst.vor_annahme_setzen`: ein Haken unmittelbar vor der Annahme, nach der Bestätigung des Journals. Der Ablauf legt darin den Zwischenstand an. Bis dahin rechnet der Kern nicht, der Stand ist also der beim Senden.
- Vorher entstand der Zwischenstand schon beim Senden. Er lag bei Rückstand vor der Zeit des Kommandos und blieb nach einem gescheiterten Sichern stehen.
- `HostKommandoVerweis` sendet über `Kern.zwischenstand_ablauf`; ohne Ablauf direkt an den Dienst. `kern.gd` ist unverändert.

## Test Evidence

| AC | Test |
|---|---|
| AC-1 bis AC-4 | `tests/integration/host/host_eingriff_zwischenstand_test.gd` (4 Fälle, Hauptszene, Kauf über die Knöpfe des Investieren-Blatts, `FakeAdapter` mit Verzug) |

Regression am 2026-12-23 auf 779c51e3 plus Nachweis-Story 023: `nachweis`, `prognose`, `host`, `simulationskern`, `spielstand` (unit und integration), 2967 Fälle, 0 nicht bestanden. Keine volle Suite.

## Files

- `src/kern/kommando_dienst.gd`, `src/kern/zwischenstand_ablauf.gd`
- `src/host/host_kommando_verweis.gd`, `src/host/host_oberflaeche.gd`

## Offen

- Nach dem Neuladen wirkt ein Journal-Kommando erst mit der nächsten Spielsekunde; so lange fehlt sein Eintrag im Nachweis.
- Web-Bau und iPhone: nicht gemessen.
