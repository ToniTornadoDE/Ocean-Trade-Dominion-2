# Story 025: Determinismus von `LT`: live, Nachholen, Kontrollverlauf und Fork

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Acceptance Criteria „Übergreifend“; AC-55 bis AC-57, AC-62)
**Requirement**: `TR-liniennetz-002`, `TR-liniennetz-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Mit dem Szenario `LT` aus Story 024 belegt diese Story, dass das Liniennetz bitgleich rechnet: sekundenweise live gegen Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen, ein Kontrollverlauf ohne einen Eingriff und der Fork. Sie zeigt auch, dass das System keine eigenen Ereignisse plant.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Fork, Kontrollverlauf, Rechenrangfolge); ADR-0005 §2
**ADR Decision Summary**: Der Zustand liegt vollständig unter dem Abschnittsschlüssel; ein Fork kopiert alles, und ein verworfener Fork ändert den Hauptverlauf nicht. Live und Nachholen folgen denselben Regeln.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Vergleich erfolgt über Prüfsumme P und die Bytes des Abschnitts, nicht über Objektidentität.

**Control Manifest Rules (this layer)**:
- Required: `kopieren()` unabhängig und tief; Bitgleichheit zwischen Live und Nachholen
- Forbidden: Zufall, `Time`, Reihenfolge-Abhängigkeit von Dictionaries
- Guardrail: E ist 0 in allen Verläufen

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-55** GIVEN das Szenario `LT`, WHEN es sekundenweise live und als Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen läuft, THEN sind alle P und die Bytes von `liniennetz` gleich und E ist 0.
- [x] **AC-56** GIVEN `LT` mit einem `takt_setzen` als weggelassenem Eingriff, WHEN der Kontrollverlauf vom Zwischenstand rechnet, THEN ist `liniennetz` bitgleich zu einem Referenzlauf ohne dieses Kommando und die spätere Linie behält ihre geloggte `quelle`.
- [x] **AC-57** GIVEN Live mit Fork, in dem `takt_setzen` und `linie_aufloesen` laufen, WHEN der Fork rechnet und verworfen wird, THEN bleiben `liniennetz`, Log und E des Hauptverlaufs unverändert; zwei Forks mit gleichem Kommando ergeben dieselben Bytes.
- [x] **AC-62 (Rest)** GIVEN das `SR-Double` und zwei Wartende `hin`, einer `zurueck`, WHEN `takt_setzen` angenommen ist, THEN liefert `abfahrten_neu(linie, hin, 2)` 2 und `abfahrten_neu(linie, zurueck, 1)` 1 Zeit, und es entsteht kein Ereignis.

---
- [x] **AC-B1** (Review Sprint 14, aus liniennetz/023) Der Zugriffszähler von `LiniennetzZustand` bleibt im Betrieb ein Null-Objekt: belegt in Live, Nachholen und Fork mit Prüfsumme und Kopie gleich mit und ohne `ZaehlenderZugriff` (liniennetz/023 belegt das nur für den Abschnitt und eine Kopie am Einzelfall).

## Implementation Notes

*Aus ADR-0001 und der GDD:*

- Die Story schreibt keine Produktionslogik; sie ist der Gesamttest. Findet er einen Unterschied, liegt der Fehler in Stories 003 bis 018 und wird dort behoben, nicht hier umgangen.
- Die Scheibengrenzen steuert das Testgerüst des Kerns (Nachholen in Scheiben); die Story nutzt dessen API.

---

## Out of Scope

- Story 026: Log-Wiedergabe mit entfernter Kennung und fehlendem Kauf
- Story 028: Zeit- und Budgetmessung

---

## Files

- `tests/integration/liniennetz/liniennetz_determinismus_lt_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_determinismus_lt_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-010-pruefketten-wirkungsfrei-am-kern.md`, `production/epics/liniennetz/story-016-abfahrten-neu-reihenfolge-und-sekunde.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md` (Fork, Nachholen, Kontrollverlauf)
- Unlocks: `production/epics/liniennetz/story-028-nachhol-budget-messung.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Fork, Nachholen und Kontrollverlauf liefern die Kern-Stories 026, 023 und 033. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Vorgezogen in Sprint 17** (S17-Bahn N), vor dem Abschluss der Kern-Stories bis 043; Grundlage liniennetz/024 (Commit ce09c0e5: `LiniennetzSrDouble`, Szenario LT).

**Test**: `tests/integration/liniennetz/liniennetz_determinismus_lt_test.gd` (6 Tests, keine Produktionsänderung).
- AC-55: `test_ac55_live_und_nachholen_in_scheiben_sind_bitgleich_und_e_ist_null`, `test_ac55_liniennetz_plant_keine_eigenen_ereignisse`
- AC-56: `test_ac56_kontrollverlauf_ohne_takt_setzen_gleicht_dem_referenzlauf`
- AC-57: `test_ac57_verworfener_fork_laesst_den_hauptverlauf_unveraendert_und_zwei_forks_gleichen_sich`
- AC-62 (Rest): `test_ac62_nach_takt_setzen_liefert_abfahrten_neu_die_wartenden_und_plant_nichts`
- AC-B1: `test_ac_b1_zugriffszaehler_aendert_pruefsumme_abschnitt_und_kopie_in_live_nachholen_und_fork_nicht`

**Entscheidungen**:
- Scheiben mit `EreignisLauf.bis` am echten Kern (wie die Kern-Tests): Scheibenende nach 1 s, 7 s und nach jedem Ereignis. Kein Lauf über `Kern.nachholen_scheibe()`, weil die Aktionen des Szenarios an festen Sekunden eingreifen.
- `linie_anlegen` ist kein Kommando des Liniennetzes; das Szenario legt Linien über `zustand().setzen` an. Die Bereit-Zeiten vor dem Taktwechsel laufen als eigene Aktion einen Tag vor dem Eingriff, damit der Zwischenstand des Kontrollverlaufs sie trägt.
- `takt_setzen` läuft als Eingriff (`NUTZ_EINGRIFF`, ID 1). Der Referenzlauf ohne Kommando endet eine Sekunde vor Tag 4; die spätere Linie wird danach mit ihrer geloggten `quelle` in Fork und Referenz gesetzt.
- Gegenprobe: ein Referenzlauf mit dem Kommando lässt AC-56 rot werden.

**Suite (2026-12-14)**: `tools/ci/run-tests.sh` Exit 100 wegen zweier fremder Tests (laufende Bahnen E und V): `engpass_modulvertrag_test.gd::test_lade_regeln_hat_drei_felder_und_ruempfe_melden_keinen_fehler` und `ereignisse_anmeldung_test.gd::test_scan_keine_phasen_oder_ids_im_quelltext`. Eigene 6 Tests grün.
