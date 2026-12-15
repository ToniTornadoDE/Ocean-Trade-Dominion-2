# Story 034: Ereignisbudget je System messen und `flotte_max` festlegen

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (höchstens 4 h, davon der größere Teil am Gerät)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Formulas: Ereignislast und Flottengrenze; Tuning Knobs `flotte_max`)
**Requirement**: `TR-schiffe-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Ereignisbudget je System ist offen: Die Kernkosten betragen 8,0 µs je Ereignis, das Planungsmittel über alle Systeme 38 µs (`c_e_us`, Platzhalter), es bleiben 30,6 µs je Ereignis für alle Fachsysteme; eine Aufteilung gibt es nicht. Nach der Nutzerentscheidung vom 2026-11-24 misst die Story, die `flotte_max` festlegt, diese Aufteilung mit dem Werkzeug aus ADR-0008. Das ist diese Story. Sie misst die Kosten je Ereignisart von Schiffe und bestätigt oder ändert den Datenwert `flotte_max` (Start 150) nicht selbst: Das Ergebnis geht an den `technical-director`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§11 Messbau erfasst Kosten je Ereignisart, §12 Ereignisbudget je System); ADR-0008: Test- und Messinfrastruktur (§7 Kosten je Ereignisart)
**ADR Decision Summary**: Der Messbau erfasst je Ereignisart Anzahl, Summe und Maximum der Kosten in µs mit der vom Host injizierten Uhr; Werte unter dem Zehnfachen der Timer-Auflösung (unter 10 ms) gelten als „nicht gemessen“ und werden über viele Scheiben aggregiert. Ein Ereignis mit Maximum über `c_max_us` fällt im Messbau durch.
**ADR Version**: 2026-12-11 (ADR-0005), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Safari löst die Zeit nur auf 1 000 µs auf; ein einzelnes Ereignis ist nicht messbar, nur die Aggregation über viele. Headless-Zeiten sind Hinweise und ersetzen die Messung am Gerät nicht.

**Control Manifest Rules (this layer)**:
- Required: Messung nur im Messbau (`messbau` an, `testbau` aus); Ergebnis als Zahlen im Bericht, nicht als Zusage
- Forbidden: Aufteilung der 38 µs im Code festschreiben
- Guardrail: Fachsysteme je Ereignis 30,6 µs für alle Systeme; `c_max_us` 2 000 µs je Ereignis

---

## Acceptance Criteria

*Aus ADR-0005 §12, EPIC.md und `design/gdd/schiffe-und-reisen.md`:*

- [ ] GIVEN den Messbau auf dem iPhone 18 Pro mit der Last aus Story 032 und dem Szenario `SR` mit echten Handlern, WHEN die Kosten je Ereignisart `liegezeit_ende`, `abfahrt` und `ankunft` in 5 Läufen nach einem Warmlauf gemessen werden, THEN liegt für jede Art Anzahl, Summe und Maximum in µs sowie der Mittelwert je Ereignis im Bericht; Werte unter der Messschwelle stehen als „nicht gemessen“.
- [ ] GIVEN die Messwerte, WHEN sie mit dem Anteil von 30,6 µs je Ereignis für alle Fachsysteme verglichen werden, THEN nennt der Bericht den Anteil von Schiffe in µs je Ereignis und in Prozent des Rests; er schlägt keine Aufteilung auf andere Systeme vor.
- [ ] GIVEN `flotte_grenze` aus Story 004 mit dem Platzhalter `ereignisse_pro_tag` 26 000 und, falls vorhanden, dem gemessenen Wert aus Story 033, WHEN der Bericht fertig ist, THEN steht `flotte_grenze` neben `flotte_max` 150, und liegt `flotte_max` darüber, ist das als Befund für den `technical-director` benannt.
- [ ] GIVEN die Messung, WHEN ein einzelnes Ereignis mit Maximum über `c_max_us` auftritt, THEN fällt die Story durch und wird als Befund gemeldet (Teilen nach ADR-0005 §11).

---

## Implementation Notes

- Das Ergebnis geht an den `technical-director`; die Aufnahme in die Messliste `production/estimates/pruefpunkt-a-messliste.md` ist Sache des `producer` (ADR-0005 §12). Diese Story ändert die Messliste nicht.
- Den Datenwert `flotte_max` (Start 150) ändert die Story nur, wenn der `technical-director` es entscheidet; die Entscheidung steht im Bericht, nicht im Code.
- Das Werkzeug ist die Messung der Kosten je Ereignisart im Messbau (Kern, Story des Epics `simulationskern` und Messbau-Steuerung des Epics `host`); diese Story schreibt keinen neuen Sensor.
- Eine Aufteilung der 38 µs je System ist nach dem ADR ausdrücklich nicht Teil dieser Entscheidung: Es geht um die Zahlen für Schiffe.

---

## Out of Scope

- Story 004: Rechnung von `flotte_grenze`
- Story 032: Burst-Grenze
- Story 033: Gerätebudget und `ereignisse_pro_tag`
- Epics der anderen Fachsysteme: deren Anteil am Ereignisbudget

---

## Files

- `tests/integration/schiffe/schiffe_ereignisbudget_test.gd`
- `production/qa/evidence/schiffe-ereignisbudget-evidence.md`
- `production/qa/evidence/schiffe-ereignisbudget-lauf-1.json` bis `-5.json`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_ereignisbudget_test.gd` OR die Messdokumentation `production/qa/evidence/schiffe-ereignisbudget-evidence.md` mit den JSON-Ergebnissen des Geräts

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-004-flottengrenze-formeln.md`, `story-032-burst-grenze-7000-ereignisse.md`, `story-033-geraetebudget-7000-ereignisse.md`; `production/epics/host/story-018-messbau-steuerung-grundlage.md`; `production/epics/simulationskern/story-007-kern-einstellungen.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md` (Messbau, Sonden; Kosten je Ereignisart); ein iPhone 18 Pro
- Unlocks: `production/epics/liniennetz/story-028-nachhol-budget-messung.md` (wartet auf die echten Fachsysteme; zusammen mit den Epics `engpass` und `fracht`)
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Messbau und Sonden liefern Kern-Stories 007 und 044; die Erfassung der Kosten je Ereignisart (ADR-0005 §11) weist keine Kern-Story aus. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-15 (Entscheidung technical-director S20-A1, Option 2 übernommen am 2026-12-15): Kante auf simulationskern/044 entfernt; die Kosten je Ereignisart liefert simulationskern/047, 044 ist eine Gerätemessung ohne Werkzeug.
