# Story 063: Geplante Zeit eines verschobenen Eintrags festhalten (Spike)

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (angelegt durch producer, Planung Sprint 21; Grundlage ADR-0005 Nachtrag 2026-12-16 zu §1 und §7, offene Frage 1)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 6 bis 10, Ereigniswarteschlange)
**Requirement**: `TR-kern-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der ADR-0005-Nachtrag vom 2026-12-16 verlangt eine Testbau-Diagnose `folgeplan_verlegung_verworfen`, die eine Verschiebung durch `ereignisse_je_sekunde_max` nicht als Abweichung zählt. Heute überschreibt `EreignisLauf._nach_naechster_sekunde_verschieben` (`src/kern/ereignis_lauf.gd`) die Zeit des Eintrags (`ereignis.zeit = sekunde + 1`). Danach kennt der Kern die ursprünglich geplante Zeit nicht mehr; eine Diagnose würde jeden verschobenen Eintrag fälschlich melden (`production/sprints/sprint-020-adr-entwuerfe.md`, Nachtrag 2, offene Frage 1). Der Fix `bd63a55e` hat das nur in Wirtschaft gelöst (veraltet ist ein Stichtag erst vor `stichtag_s`), nicht im Kern.

Der Spike klärt, wie der Kern die geplante Zeit festhält, und baut den kleinsten Weg, der Prüfsumme, Spielstand und Log nicht berührt.

**ADR Governing Implementation**: ADR-0005 §1 (Nachtrag 2026-12-16 „Verlegen eines Termins“, vom Nutzer freigegeben am 2026-12-16, `3a2956ea`); ADR-0001 (Warteschlange, Determinismus)
**ADR Decision Summary**: Ein Eintrag, der später als geplant eintrifft, gilt nicht deshalb als veraltet, weil der Kern ihn wegen `ereignisse_je_sekunde_max` in eine spätere Sekunde verschiebt. Die Diagnose ändert weder E noch Prüfsumme noch Schlange; Spieler- und Messbau prüfen nicht und haben keine Kosten.
**ADR Version**: 2026-12-11 (ADR-0005, Last Verified; Nachtrag 2026-12-16)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API.

---

## Acceptance Criteria

- [ ] **AC-1** Entscheidung im Completion-Abschnitt: Wo hält der Kern die geplante Zeit eines Eintrags (eigenes Feld am `Ereignis`, Vermerk in der Schlange oder anderer Weg)? Mit Begründung und den verworfenen Wegen.
- [ ] **AC-2** Nach einer Verschiebung durch `ereignisse_je_sekunde_max` liefert der Kern für den Eintrag die ursprünglich geplante Zeit; ohne Verschiebung ist sie gleich `ereignis.zeit`. Unit-Test mit Höchstzahl 1 und zwei Einträgen in derselben Sekunde.
- [ ] **AC-3** Die geplante Zeit geht nicht in Prüfsumme, Spielstand, Log und Schlüsselvergleich ein: Prüfsumme und Golden Run sind unverändert, die Gesamtsuite ist grün.
- [ ] **AC-4** Fork-Kopie und Laden: Eine Kopie der Schlange trägt die geplante Zeit mit; nach dem Laden (Schlange aus dem Zustand neu gebaut) gilt die geplante Zeit gleich der gespeicherten Zeit. Die Abweichung ist im Completion-Abschnitt genannt, falls sie für simulationskern/064 eine Rolle spielt.

---

## Implementation Notes

- Nur Kern: `src/kern/ereignis_lauf.gd`, gegebenenfalls `src/kern/ereignis.gd` oder die Warteschlange. Fachsysteme nicht anfassen.
- Ein zusätzliches Feld muss in Fork-Kopien mitlaufen (`KernFork`), darf aber nicht serialisiert werden.

---

## Out of Scope

- Die Diagnose selbst: simulationskern/064
- Änderungen an Fachsystemen; Änderungen an `design/` und `docs/`

---

## Files

- `src/kern/ereignis_lauf.gd`, `src/kern/ereignis.gd` (falls dort das Feld liegt)
- `tests/unit/simulationskern/simulationskern_geplante_zeit_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_geplante_zeit_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md`, `production/epics/simulationskern/story-058-folgeplan-nach-kommandos-und-ueber-systemgrenzen.md` (beide Complete)
- Unlocks: `production/epics/simulationskern/story-064-diagnose-folgeplan-verlegung-verworfen.md`
