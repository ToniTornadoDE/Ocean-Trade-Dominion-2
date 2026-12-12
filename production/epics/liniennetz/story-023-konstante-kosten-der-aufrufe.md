# Story 023: Konstante Kosten von Reservierung und `abfahrt_erfolgt`

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Acceptance Criteria „Leistung“; AC-65)
**Requirement**: `TR-liniennetz-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Für `abfahrt_reservieren` gibt es kein belegtes µs-Budget je Aufruf; der Kern nennt nur den vorläufigen Mittelwert 38 µs je Ereignis über alle Fachsysteme. Diese Story belegt deshalb die abgeleitete Eigenschaft: Der Aufruf berührt unabhängig von Linienzahl und Zahl bisheriger Reservierungen konstant viele Felder. Das Zählen geschieht im Test über einen Zugriffszähler, nicht über eine Zeitmessung.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Sonden und Test-Seams); Budgetrahmen in ADR-0005 §12
**ADR Decision Summary**: Tests laufen headless mit gdUnit4 und Test-Seams; ein Budget je System gibt es nicht, jede Story misst ihren Anteil über ihre Kriterien. Bei fehlendem belegtem Budget wird kein µs-Wert erfunden.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Zugriffszähler ist ein Test-Seam am Zustandscontainer; er ist im Produktionsbau ein leerer Rumpf ohne Kosten.

**Control Manifest Rules (this layer)**:
- Required: Fachsysteme je Ereignis teilen sich Rest 30,6 µs über alle Systeme; keine Aufteilung je System
- Forbidden: Erfundene µs-Grenzen im Test
- Guardrail: Der Test bricht, wenn die Zahl berührter Felder mit der Linienzahl wächst

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-65** GIVEN ein Zugriffszähler im Test und 1 beziehungsweise 12 Linien mit 0 beziehungsweise 100 Reservierungen, WHEN eine Reservierung oder ein `abfahrt_erfolgt` läuft, THEN berührt der Aufruf in allen Fällen dieselbe Zahl an Feldern: die einer Linie und Richtung, bei `abfahrt_erfolgt` zusätzlich ein Fenster mit höchstens N Einträgen.
- [ ] Der Test nennt die gemessene Feldzahl in der Ausgabe, damit eine Änderung auffällt.

---

## Implementation Notes

*Aus ADR-0008 und ADR-0005 §12:*

- Der Zähler wird über eine kleine Schnittstelle `ZugriffsZaehler` in den Zustandscontainer eingehängt; im Test zählt er, im Spiel ist er ein Null-Objekt. Er darf Bitgleichheit und Prüfsumme nie beeinflussen.
- Die Linienfindung läuft über ein Dictionary mit Schlüssel `quelle`, nicht über eine lineare Suche; der Test belegt das mit 12 Linien.
- Die Nachhol-Messung auf Zielgerät steht in Story 028.

---

## Out of Scope

- Story 028: Nachhol-Budget auf dem Zielgerät
- Ein µs-Budget je `abfahrt_reservieren`: nicht belegt, nicht erfunden (offener Punkt des Epics)

---

## Files

- `src/systeme/liniennetz/liniennetz_zustand.gd` (Seam)
- `tests/unit/liniennetz/liniennetz_konstante_kosten_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_konstante_kosten_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md`, `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md`
- Unlocks: `production/epics/liniennetz/story-028-nachhol-budget-messung.md`
