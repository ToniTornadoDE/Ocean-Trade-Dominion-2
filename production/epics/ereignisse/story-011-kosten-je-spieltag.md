# Story 011: Kosten je Spieltag: Anzahl und Sonde

> **Epic**: Ereignisse (klein)
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/ereignisse.md` (Formulas, Kosten; AC-34)
**Requirement**: `TR-ereignisse-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System kostet etwa 3 Kern-Ereignisse und 15 Ziehungen je Spieltag. AC-34 zählt die Ereignisse im ungünstigsten Abstand. TR-ereignisse-010 ist nur teilweise durch ADR-0005 §12 gedeckt; laut Epic misst diese Story den Anteil mit der Kostensonde aus ADR-0008 §7, ohne eigene ADR.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§12, nur teilweise); ADR-0008: Test- und Messinfrastruktur (§7 Sonden)
**ADR Decision Summary**: Das gemeinsame Ereignisbudget ist nicht auf Systeme verteilt; der Messbau erfasst je Ereignisart Anzahl, Summe und Maximum der Kosten.
**ADR Version**: 2026-12-11 (ADR-0005), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeitmessung nur in der Sonde des Messbaus, nie im Fachsystem (`Time` dort verboten).

**Control Manifest Rules (this layer)**:
- Required: Messbau über `KernEinstellungen.messbau`
- Forbidden: `Time`, `OS` im Fachsystem
- Guardrail: Rest 30,6 µs je Ereignis für alle Fachsysteme; ein Ereignis über `c_max_us` fällt im Messbau durch

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [ ] **AC-34** GIVEN `EV-R0` und einen `ZW-Stub`, der für jeden Abstandsindex 8k + 4 den Wert 0 liefert (immer 43 200 s), WHEN 14 Tage ab S laufen (bis S + 1 209 599), THEN gibt es genau 28 `ereignis_planen` bei S + 43 200 · j für j = 0 bis 27, am Ende ist k = 28, jeder Spieltag enthält genau 2 Planungen, und es gibt höchstens 28 `ereignis_beginn` und 28 `ereignis_ende`, zusammen höchstens 84 Kern-Ereignisse dieses Systems. Dieses AC misst keine Zeit.
- [ ] **TR-ereignisse-010 (Epic, Untraced Requirements)** GIVEN den Messbau und denselben 14-Tage-Lauf, WHEN die Kostensonde je Ereignisart ausgewertet wird, THEN sind Anzahl, Summe und Maximum für `ereignis_planen`, `ereignis_beginn` und `ereignis_ende` protokolliert, und kein Maximum liegt über `c_max_us`. Der Wert ist ein Messbefund, kein Grenzwert dieses Systems.

---

## Implementation Notes

- AC-34 läuft im Testbau ohne Zeitmessung; der Sondenlauf läuft im Messbau getrennt.
- Ergebnis der Sonde in den Completion Notes festhalten.

---

## Out of Scope

- Verteilung des Ereignisbudgets auf Systeme (bewusst nicht entschieden, ADR-0005 §12)

---

## Files

- `tests/unit/ereignisse/ereignisse_kosten_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_kosten_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-008-beginn-ende-und-aufraeumen.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md`, `production/epics/simulationskern/story-050-kern-zusammenfuehrung-fork-strom-sonde.md`
- Unlocks: keine
