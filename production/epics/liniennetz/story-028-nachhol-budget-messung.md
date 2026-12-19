# Story 028: Nachhol-Budget: 48 Stunden mit echten Systemen messen

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Acceptance Criteria „Leistung“; AC-66)
**Requirement**: `TR-liniennetz-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Auf dem Zielgerät (iPhone 18 Pro) wird 48 Stunden Spielzeit mit der Ereignisdichte `SZ` und den echten Fachsystemen nachgeholt. Die reine Rechenzeit muss unter `nachhol_budget_us` (2 000 000) liegen. Die Kosten je `abfahrt_reservieren` werden ohne Grenzwert berichtet, weil es kein belegtes Budget je Aufruf gibt.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Sonden für die Scheibenzeit, Messbau)
**ADR Decision Summary**: Der Messbau erfasst je Ereignisart Anzahl, Summe und Maximum der Kosten über Sonden; Messungen laufen auf dem Zielgerät und sind vorläufig, bis sie dort wiederholt wurden.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Das Gerät und der Web-Build (Safari/WebKit) bestimmen die Zahl; Messwerte vom Desktop-Chrome gelten nicht als Beleg (Prüfpunkt-A-Messung des Kerns).

**Control Manifest Rules (this layer)**:
- Required: Messbau über `KernEinstellungen.messbau`; ein Ereignis mit Maximum über `c_max_us` fällt durch
- Forbidden: Ein erfundener Grenzwert je Aufruf
- Guardrail: Fachsysteme je Ereignis teilen Rest 30,6 µs (Planungsmittel 38 µs, Platzhalter)

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-66** GIVEN das iPhone 18 Pro und die `SZ`-Dichte mit echten Fachsystemen, WHEN 48 Stunden nachgeholt werden, THEN liegt die reine Rechenzeit unter `nachhol_budget_us` (2 000 000); die Kosten je `abfahrt_reservieren` werden ohne Grenzwert berichtet. *(Headless: `tests/integration/liniennetz/liniennetz_nachhol_budget_test.gd`, `test_ac66_nachholen_48h_echte_systeme_berichtet_kosten_je_reservierung`; iPhone 18 Pro: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.)*
- [x] Der Messbericht nennt Gerät, Build, Datum, Zahl der Reservierungen und Summe und Maximum der Kosten je Aufruf; er liegt in `production/qa/evidence/`. *(`production/qa/evidence/liniennetz-nachhol-budget-evidence.md`: Headless-Gerät, Build, Datum, 134 Reservierungen, Summe und Maximum je Aufruf; Gerätezeile nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.)*

---

## Implementation Notes

*Aus ADR-0008 §7:*

- Die Story nutzt die Sonde des Messbaus und schreibt keine neue Produktionslogik. Ist die Zeit über dem Budget, wird kein Wert in dieser Story erhöht; der Befund geht an `technical-director` (Revisionsklausel von ADR-0001, „Messung an Prüfpunkt A“).
- Die Messung wird als Messbericht abgelegt, nicht als automatischer Test, weil das Zielgerät fehlt; ein Messbau-Lauf im Desktop-Test ist nur ein Vorversuch.

---

## Out of Scope

- Story 023: konstante Feldzahl je Aufruf
- Ein Budget je `abfahrt_reservieren` (GDD Open Questions, vom Nutzer am 2026-11-24 so entschieden)

---

## Files

- `tests/integration/liniennetz/liniennetz_nachhol_budget_test.gd` (statt `tests/performance/`: Testwurzel nach `.claude/docs/directory-structure.md`)
- `production/qa/evidence/liniennetz-nachhol-budget-evidence.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/` oder ein dokumentierter Messlauf `production/qa/evidence/liniennetz-nachhol-budget-evidence.md`

**Status**: [x] Headless-Test grün (2 Fälle, 3 Läufe am 2026-12-19). [x] Messbericht `production/qa/evidence/liniennetz-nachhol-budget-evidence.md`. [x] Messung am iPhone 18 Pro: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-023-konstante-kosten-der-aufrufe.md`, `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/schiffe/story-031-determinismus-standardszenario.md` (echtes System; Story 031 setzt alle fachlichen Schiffe-Stories voraus), `production/epics/simulationskern/story-007-kern-einstellungen.md`, `production/epics/simulationskern/story-012-sz-standardszenario-fixture.md`, `production/epics/simulationskern/story-044-messung-nachholen-und-scheibe.md` (Messbau, `SZ`, Sonden)
- Unlocks: None
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Bauschalter `messbau` liefert Kern-Story 007, `SZ` Kern-Story 012, die Sonden Kern-Story 044. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `schiffe` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
- Vermerk 2026-12-14 (technical-director): Status von Blocked auf Ready. Die Kanten sind seit 2026-12-13 verengt; die Reihenfolge regeln schiffe/031 und Kern-Story 044 (beide Ready). „Blocked“ war ein Reihenfolge-Status, kein Design-Blocker.

---

## Completion Notes (2026-12-19)

**Gebaut:** `tests/integration/liniennetz/liniennetz_nachhol_budget_test.gd` (2 Fälle). Echter Kern mit den produktiven Fachsystemen, zwei Reedereien mit je einer Linie und 60 Schiffen, 48 h Nachholen. Eine messende `LiniennetzApi` (delegiert an die echte) zählt `abfahrt_reservieren` und misst Summe und Maximum je Aufruf; Schiffe bekommt sie über den öffentlichen Hook `apis_verdrahten` mit eigenem `ApiRegister`. Keine Änderung an `src/`.

**Gemessen (headless, Debug-Bau, Desktop, 3 Läufe):** 134 Reservierungen in jedem Lauf, 0 ohne Abfahrt; Summe je Aufruf 2 981 bis 5 360 µs, Maximum 44 bis 66 µs; Wanduhr gesamt 1 550 701 bis 3 161 174 µs (Lauf 1 über dem Ziel 2 000 000 µs). Nach ADR-0008 §7 kein Urteil; die Last ist nicht die `SZ`-Dichte.

**Entscheidungen:** Keine Zeit-Assertion im Test (Headless-Zeit ist kein Beleg, ein Grenzwert würde flackern); geprüft werden Zählung, Live-Zustand, Fehlerwert 0 und Spielzeit +48 h, dazu eine Gegenprobe ohne Abwesenheit. Der 48-h-Test aus simulationskern/044 schließt das echte Liniennetz ein, berichtet aber keine Kosten je Reservierung; deshalb der eigene Test.

**Offen:** Messweg am Gerät (Messbau-Preset, Sondensteuerung im Host) wie bei simulationskern/044. Kein voller `/code-review`- und `/story-done`-Lauf; Selbstprüfung: jedes AC hat einen Beleg, Dateien vorhanden, Test grün.

- **Abschluss (Bahn D, 2026-12-19):** AC-66 und Messbericht am iPhone 18 Pro nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Belegt ist der Headless-Teil mit echten Systemen.
