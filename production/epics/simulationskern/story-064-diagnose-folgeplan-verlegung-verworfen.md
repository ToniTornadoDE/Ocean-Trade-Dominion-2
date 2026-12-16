# Story 064: Kern-Diagnose `folgeplan_verlegung_verworfen`

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (angelegt durch producer, Planung Sprint 21; Befund B4, ADR-0005 Nachtrag 2026-12-16; beginnt erst nach simulationskern/063)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 6 bis 10, Ereigniswarteschlange)
**Requirement**: `TR-kern-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B4 (`production/sprints/sprint-020-td-befunde.md`): Der Kern verwirft einen Folgeplan-Eintrag, dessen Identität `(art, quelle, nummer)` schon in der Schlange steht, auch wenn seine Zeit abweicht (`EreignisLauf._system_einreihen`). Das ist vertragsgemäß. Fracht und Wirtschaft liefern feste Nummern (0); würde eines davon einen eingereihten Termin verlegen, ginge die neue Zeit stumm verloren. Damit der Verstoß nicht stumm bleibt, meldet der Testbau ihn.

**ADR Governing Implementation**: ADR-0005 §1 (Nachtrag 2026-12-16, Punkt 2 „Diagnose“, vom Nutzer freigegeben am 2026-12-16, `3a2956ea`)
**ADR Decision Summary**: Im Testbau meldet der Kern einen Folgeplan-Eintrag, dessen Identität in der Schlange steht und dessen Zeit von der geplanten Zeit des eingereihten Eintrags abweicht, als Diagnose `folgeplan_verlegung_verworfen` mit Art und Quelle. Eine Verschiebung durch `ereignisse_je_sekunde_max` zählt nicht als Abweichung. Die Diagnose ändert weder E noch Prüfsumme noch Schlange; Spieler- und Messbau prüfen nicht und haben keine Kosten.
**ADR Version**: 2026-12-11 (ADR-0005, Last Verified; Nachtrag 2026-12-16)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; Testbau-Erkennung wie bei den bestehenden Invariantenprüfungen des Kerns.

---

## Acceptance Criteria

- [ ] **AC-1** Liefert ein System im Testbau einen Folgeplan-Eintrag, dessen Identität in der Schlange steht und dessen Zeit von der geplanten Zeit des eingereihten Eintrags abweicht, meldet der Kern die Diagnose `folgeplan_verlegung_verworfen` mit Art und Quelle. Im Spieler- und Messbau gibt es keine Meldung und keinen Vergleich.
- [ ] **AC-2** Die Diagnose ändert weder E noch Prüfsumme noch Schlange.
- [ ] **AC-3** Ein Eintrag, den der Kern wegen `ereignisse_je_sekunde_max` in eine spätere Sekunde verschoben hat, löst keine Diagnose aus (Vergleich gegen die geplante Zeit aus simulationskern/063).
- [ ] **AC-4** Die Gesamtsuite läuft mit der Diagnose ohne Meldung (Fracht, Wirtschaft, Ereignisse, Schiffe verlegen heute nichts). Meldet ein Bestandstest, hält die Story an und meldet den Fall an den technical-director.

---

## Implementation Notes

- Ort: `EreignisLauf._system_einreihen` (`src/kern/ereignis_lauf.gd`).
- Feste Nummern bleiben zulässig, solange ein System die Zeit eines eingereihten Termins nie ändert (Nachtrag, Punkt 1); die Diagnose fängt den Verstoß.

---

## Out of Scope

- Umstellung eines Fachsystems auf laufende Nummern
- Kern-Invariante „kein Ereignis vor der Laufzeit“ (Vorschlag aus der Einordnung zu wirtschaft/027, eigene Story)
- Änderungen an `design/` und `docs/`

---

## Files

- `src/kern/ereignis_lauf.gd`
- `tests/unit/simulationskern/simulationskern_folgeplan_verlegung_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_folgeplan_verlegung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-063-geplante-zeit-verschobener-eintraege.md` (blockiert, bis 063 Complete ist)
- Unlocks: keine
