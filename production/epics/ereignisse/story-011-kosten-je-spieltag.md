# Story 011: Kosten je Spieltag: Anzahl und Sonde

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] **AC-34** GIVEN `EV-R0` und einen `ZW-Stub`, der für jeden Abstandsindex 8k + 4 den Wert 0 liefert (immer 43 200 s), WHEN 14 Tage ab S laufen (bis S + 1 209 599), THEN gibt es genau 28 `ereignis_planen` bei S + 43 200 · j für j = 0 bis 27, am Ende ist k = 28, jeder Spieltag enthält genau 2 Planungen, und es gibt höchstens 28 `ereignis_beginn` und 28 `ereignis_ende`, zusammen höchstens 84 Kern-Ereignisse dieses Systems. Dieses AC misst keine Zeit.
- [x] **TR-ereignisse-010 (Epic, Untraced Requirements)** GIVEN den Messbau und denselben 14-Tage-Lauf, WHEN die Kostensonde je Ereignisart ausgewertet wird, THEN sind Anzahl, Summe und Maximum für `ereignis_planen`, `ereignis_beginn` und `ereignis_ende` protokolliert, und kein Maximum liegt über `c_max_us`. Der Wert ist ein Messbefund, kein Grenzwert dieses Systems.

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

**Status**: [x] `tests/unit/ereignisse/ereignisse_kosten_test.gd` besteht (3 Tests)

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-008-beginn-ende-und-aufraeumen.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md`, `production/epics/simulationskern/story-050-kern-zusammenfuehrung-fork-strom-sonde.md`
- Unlocks: keine


## Completion Notes
**Completed**: 2026-12-14 (Lane V, Sprint 18)
**Criteria**: 2/2 passing, nichts aufgeschoben
**Deviations**: None. Kein Produktionscode geändert; die Story ist reine Testarbeit.
**Test Evidence**: `tests/unit/ereignisse/ereignisse_kosten_test.gd`
**Reviewed by**: self, no independent review (Phasen von /code-review und /story-done aus den SKILL.md selbst ausgeführt, kein Helfer-Agent)

- AC-34 `test_ac34_vierzehn_tage_28_planungen_und_hoechstens_84_ereignisse`: echter Kern, ohne Messbau, `ZW-Stub` liefert für 8k + 4 den Wert 0. Der Lauf geht Tag für Tag (S + 86 399, dann je 86 400 s bis S + 1 209 599): k wächst je Spieltag um genau 2, am Ende k = 28, F und Kern-E 0, Beginne und Enden zusammen mit den 28 Planungen unter 84. Beginne zählt `FN-Double`, Enden sind Beginne minus noch aktive Ereignisse. Gegenprobe: mit Abstandswert 4 000 000 000 statt 0 schlägt der Test fehl (17 Prüfungen).
- TR-ereignisse-010: `test_sonde_bucht_je_ereignisart_anzahl_summe_und_maximum_mit_virtueller_uhr` (Messbau, `FakeScheibe`, 100 µs je Aufruf: 28 Planungen, Summe = 100 · Anzahl, Maximum 100, nichts durchgefallen) und `test_sonde_messbefund_mit_wanduhr_protokolliert_die_drei_arten` (Wanduhr, nur die Zählungen sind zugesichert).
- Messbefund der Sonde mit der Wanduhr (Rechner dieser Sitzung, kein Referenzgerät, kein iPhone): `ereignis_planen` Anzahl 28, Summe 7912 µs, Maximum 1935 µs; `ereignis_beginn` 24, 2568 µs, Maximum 131 µs; `ereignis_ende` 20, 1554 µs, Maximum 100 µs; durchgefallen: keine. Die Summen liegen unter der Messschwelle, ein Mittelwert (`mittel_us`) wird daher nicht ausgegeben (-1). Das Maximum gegen `c_max_us` gilt am Referenzgerät; dort ist der Wert nachzumessen. Es ist ein Befund, kein Grenzwert dieses Systems.
- Rot-Lauf: Der erste Lauf der neuen Datei war rot (Kern-E 9), weil die Höchstzahl je Sekunde auf Vorgabe 1 stand und Enden mit Planungen in dieselbe Sekunde fielen. Das war ein Fehler im Aufbau des Tests, kein Fehler im Code: Der Test setzt jetzt `ereignisse_je_sekunde_setzen(7000)` wie der Fork-Test. Ein Lauf, der einen Produktionsfehler zeigte, gab es nicht; die Story verlangt keinen neuen Code.
- Eigene Entscheidungen: (1) Die Sonde kommt über `klasse_b_uebernehmen` mit den Klasse-B-Werten aus `tests/fixtures/simulationskern/kern_regeln.json` in den Kern. `assets/data/regeldaten/regeldaten.json` trägt `messschwelle_us` und `c_max_us` nicht, deshalb ist die Sonde mit den Echtdaten im Spiel `null`. (2) Das "getrennt" der Implementation Notes heißt: AC-34 läuft ohne Messbau, die Sondentests mit Messbau, in getrennten Läufen.
