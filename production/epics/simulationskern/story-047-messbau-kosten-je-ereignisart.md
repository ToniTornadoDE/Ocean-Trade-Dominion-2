# Story 047: Kosten je Ereignisart im Messbau

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Formulas `scheiben_budget`, Output Range; Tuning Knobs `c_max_us`, `c_e_us`)
**Requirement**: `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story baut das Messwerkzeug, nicht die Messung: Im Messbau erfasst der Kern je Ereignisart Anzahl, Summe und Maximum der Kosten in µs, gemessen mit der Uhr des `ScheibenPort`. Ein Ereignis mit Maximum über `c_max_us` fällt im Messbau durch. Die Zahlen selbst messen Fracht Story 013 und Schiffe Story 034 am Referenzgerät; Ergebnis an den `technical-director` (ADR-0005 §12).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§11 letzter Absatz, §12); ADR-0008: Test- und Messinfrastruktur (§7 Scheibenzeit und Kosten je Ereignisart)
**ADR Decision Summary**: Der Messbau, geschaltet über `KernEinstellungen.messbau` und nicht über `testbau`, erfasst je Ereignisart Anzahl, Summe und Maximum in µs mit der vom Host injizierten Uhr. Sonden ändern keinen Zustand. Werte unter dem Zehnfachen der Safari-Auflösung (1 000 µs, also unter 10 ms) gelten als „nicht gemessen“ und werden über viele Scheiben aggregiert. Ein Ereignis mit Maximum über `c_max_us` fällt im Messbau durch.
**ADR Version**: 2026-12-11 (ADR-0005), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Uhr nur über `ScheibenPort` (Wanduhr-µs des Hauptthreads), nie `Time.get_ticks_usec()` im Kern. Safari löst 1 ms auf; Headless-Zeiten sind nur Regressionshinweise (ADR-0008 §7).

**Control Manifest Rules (this layer)**:
- Required: Sonden laufen nur im Messbau und lesen `KernEinstellungen.messbau`; `testbau` und `messbau` nie zugleich (Story 007)
- Forbidden: Sonde, die Zustand ändert oder im Spielerbetrieb die Uhr liest; einzelne Werte unter 10 ms als Messwert berichten
- Guardrail: Kern 8,0 µs je Ereignis (Spike 2, künstliche Ereignisse); Planungsmittel `c_e_us` 38 µs, Platzhalter

---

## Acceptance Criteria

*Aus ADR-0005 §11 und §12, ADR-0008 §7 sowie `design/gdd/simulationskern.md` (Formulas `scheiben_budget`):*

- [x] **AC-1** GIVEN `messbau = true`, `testbau = false`, eine `FakeScheibe` mit festem Zeitschritt und ein Lauf mit Ereignissen zweier Arten, WHEN der Lauf endet, THEN liefert die Sonde je Ereignisart Anzahl, Summe und Maximum in µs, die genau den virtuellen Zeiten der `FakeScheibe` entsprechen.
- [x] **AC-2** GIVEN `messbau = false` (Spielerbetrieb oder Testbau), WHEN derselbe Lauf rechnet, THEN liest der Kern für die Sonde die Uhr kein einziges Mal (Zähler der `FakeScheibe`), und die Sonde meldet keine Werte.
- [x] **AC-3** GIVEN `SZ` einmal mit und einmal ohne Messbau, WHEN beide Läufe dieselbe Zielzeit erreichen, THEN sind Prüfsumme, E und Kommando-Log gleich; die Sonde ändert keinen Zustand.
- [x] **AC-4** GIVEN eine Ereignisart, deren Maximum `c_max_us` + 1 erreicht, und eine mit Maximum genau `c_max_us`, WHEN der Messbau auswertet, THEN fällt nur die erste durch und wird mit Art und Maximum benannt. `c_max_us` liest der Test aus der Klasse-B-Datei, nicht als Zahl im Code.
- [x] **AC-5** GIVEN eine Ereignisart, deren Summe über alle Ereignisse unter 10 000 µs bleibt, WHEN die Sonde berichtet, THEN steht für diese Art „nicht gemessen“ statt eines Mittelwerts; ab 10 000 µs Summe steht der Mittelwert je Ereignis. Die Schwelle kommt aus Daten, nicht aus dem Code.
- [x] **AC-6** GIVEN ein Kommando (Phase 255) im Lauf, WHEN die Sonde berichtet, THEN erscheint es nicht als Ereignisart; erfasst werden nur Ereignisse, die ein Fachsystem über `ereignis_behandeln` verarbeitet.

---

## Implementation Notes

- Messpunkt: um den Aufruf `system.ereignis_behandeln(ereignis)` in `src/kern/ereignis_lauf.gd` (`_ereignis_ausfuehren`), einschließlich der synchronen Fachaufrufe im selben Ereignis. Ob `abschluss_nach_aufruf` mitzählt, entscheidet der `technical-director`; Vorschlag: ja, weil es die Scheibe belastet.
- Die Sonde liegt außerhalb des Zustands, wie die Verwaltungsdaten; sie gehört nicht in die Prüfsumme und nicht in den Spielstand. Ein Fork misst nicht (Prognose und Kontrollverläufe sind keine Messung je Ereignisart des Hauptverlaufs), es sei denn, der `technical-director` entscheidet anders.
- **Offener Punkt (technical-director):** `c_max_us` ist 2 000 µs, die Messschwelle 10 000 µs. Auf Safari liegt ein einzelnes Ereignis zwischen 2 und 10 ms also unter der Messschwelle. Die Story prüft das Durchfallen gegen das rohe Maximum und kennzeichnet „gemessen“ getrennt; ob ein Durchfallen unter der Schwelle als Befund zählt, ist eine Entscheidungslücke, kein ADR-Block.
- Median und Warmlauf aus ADR-0008 §7 gelten für die Scheibenzeit (Story 044), nicht für diese Sonde.
- Den Bericht an den Host und die Ausgabe am Gerät liefert die Messbau-Steuerung (`production/epics/host/story-018-messbau-steuerung-grundlage.md`); diese Story stellt nur die abfragbaren Werte bereit.

---

## Out of Scope

- Story 044: Scheibenzeit und Nachholen am Referenzgerät
- Messung der Zahlen je System: Fracht Story 013, Schiffe Story 034
- Messwert `ki_zug_us` und seine Warnschwelle 380 µs (ADR-0005 §11, KI-Zug)
- Teilen eines Ereignisses über `c_max_us` durch das besitzende System (Stories der Fachsysteme)
- Host-Epic: Messbau-Steuerung und Ausgabe

---

## Files

- `src/kern/ereignis_kosten_sonde.gd` (neu)
- `src/kern/ereignis_lauf.gd` (Messpunkt, nur bei `messbau`)
- `tests/unit/simulationskern/simulationskern_ereignis_kosten_sonde_test.gd`
- `tests/fixtures/simulationskern/kern_regeln.json` (additiv: `c_max_us`, `messschwelle_us` als Text, Klasse B)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_ereignis_kosten_sonde_test.gd` — must exist and pass

**Status**: [x] Created, passing (7 Tests, Suite 1149/1149, Exit 0)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md` (`ScheibenPort`), `production/epics/simulationskern/story-007-kern-einstellungen.md` (`messbau`), `production/epics/simulationskern/story-009-fakes-uhr-scheibe-sichtbarkeit.md` (`FakeScheibe`), `production/epics/simulationskern/story-012-sz-standardszenario-fixture.md` (AC-3), `production/epics/simulationskern/story-014-pruefsumme.md` (AC-3), `production/epics/simulationskern/story-017-terminkalender-und-sekundengrenze.md` (Ereignislauf)
- Unlocks: `production/epics/fracht/story-013-einplanung-und-ereignisbudget.md`, `production/epics/schiffe/story-034-ereignisbudget-je-system-und-flotte-max.md`

---

## Completion Notes

**Completed**: 2026-12-13
- Sonde `EreignisKostenSonde` liest `KernEinstellungen.messbau` und die Uhr des `ScheibenPort` nur im Messbau. `EreignisLauf.sonde_setzen()` hängt sie an; Messpunkt in `_ereignis_ausfuehren` um `ereignis_behandeln`, Strom und `abschluss_nach_aufruf` (Vorschlag der Story: Abschluss zählt mit). Forks erben keine Sonde.
- c_max_us gegen Messschwelle: rohes Maximum prüft `durchgefallen()`, `gemessen()` / `mittel_us()` (Summe >= Schwelle, sonst `NICHT_GEMESSEN`) laufen getrennt. Ob Durchfallen unter der Schwelle ein Befund ist, bleibt Entscheidung des `technical-director`.
- Schwellen aus Klasse B als Text, gelesen mit `Ganzzahl.lesen`.
- Offen: Die Sonde wird noch nicht im Kern verdrahtet (`Kern` baut keinen `EreignisLauf` in `src/`; kern.gd absichtlich unberührt, parallele Instanzen). Verdrahtung und Werte aus der Datei liefert die Messbau-Steuerung (host/story-018) beziehungsweise die Story, die den Lauf in den Kern setzt.
- AC-3: Vergleich auf Lauf-Ebene (Abschnitt, Prüfsumme über den Abschnitt, E, Spielzeit, Behandelt-Zahl); ein Kommando-Log gibt es im `EreignisLauf` nicht.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES; Status bleibt Complete.
- AC-1 bis AC-6 belegt (7 Tests); Sonde liest die Uhr ohne `messbau` nie; Forks erben keine Sonde (`EreignisLauf.duplizieren` setzt sie nicht).
- Befund (ADVISORY) `ereignis_kosten_sonde.gd` `erfassen`: Eine negative Dauer (Uhr läuft rückwärts) senkt die Summe. Der Port garantiert Monotonie nicht ausdrücklich; Klammern mit `maxi(0, dauer_us)` wäre klein, bleibt aber bis zur Verdrahtung offen.
- Befund (ADVISORY) AC-3: Das Kommando-Log wird nicht verglichen, weil der `EreignisLauf` keines hält; die Sonde berührt es nicht.
- Offen: Verdrahtung der Sonde im Kern (Host story-018) und die Entscheidung des `technical-director` zu Durchfallen unter der Messschwelle.
