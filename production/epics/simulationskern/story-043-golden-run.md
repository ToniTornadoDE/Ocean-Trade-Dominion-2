# Story 043: Golden-Run in Chrome, Safari und headless

> **Epic**: Simulationskern
> **Status**: In Progress
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, nur der Aufbau; der iPhone-Lauf zählt als Handzeit)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria, Golden-Run; Regel 10)
**Requirement**: `TR-kern-001`, `TR-kern-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Golden-Run beweist Bitgleichheit des Kerns auf Headless, Chrome und Safari am Referenzgerät. Die Headless-Referenz schreibt ein Ergebnis-JSON (Prüfsumme als Text); Chrome läuft über Playwright gegen den HTTPS-Web-Build; Safari läuft am iPhone über einen HTTPS-Server und Ergebnis-Upload, nicht über Playwright-WebKit.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§5 Golden-Run); ADR-0003: Host, Hauptschleife und Web-Plattform (§1, Web-Export-Presets)
**ADR Decision Summary**: Der Golden-Run läuft mit `log_voll` und meldet E und alle System-Zähler; jeder Wert über 0 ist ein Fehlschlag. Playwright-WebKit gilt nicht als Safari-Nachweis.
**ADR Version**: 2026-12-07 (ADR-0008), 2026-12-12 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Build ohne Threads (`variant/thread_support=false`). Bitgleichheit bei 2^62 + (2^62 − 1), MurmurHash3-Vektoren und Bereichsgrenzen ist in Spike 1 belegt, am echten Kern aber noch zu belegen. Browser-Prüfungen laufen über das Plugin `playwright@claude-plugins-official` (Nutzervorgabe); eine `@playwright/test`-Suite entsteht erst mit einem Web-Build.

**Control Manifest Rules (this layer)**:
- Required: Golden-Run headless, Chrome über Playwright, Safari am iPhone über HTTPS-Server
- Required: Das dritte Web-Export-Preset `testbau` trägt die Testgerüst-Szene unter `tests/web/`
- Forbidden: Golden-Run nur mit Playwright-WebKit als Safari-Nachweis

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-49** GIVEN der Web-Build, WHEN die Sonde 2^62 + (2^62 − 1), die MurmurHash3-Testvektoren und die Bereichsgrenzen rechnet, THEN sind alle Ergebnisse in beiden Browsern bitgleich zur Headless-Referenz. *(Spike 1: JA, 9 von 9 Sonden.)*
- [ ] **AC-50** GIVEN drei feste Seeds mit festem Log, WHEN jeder Lauf in beiden Browsern und headless ohne UI rechnet, THEN sind die Prüfsummen je Seed identisch und E ist 0. *(Spike 1: am Ersatzlauf; am Szenario `SZ` nicht gemessen.)*

---

## Implementation Notes

- Tests liegen unter `tests/integration/web/` (ADR-0008 §2), nicht unter `tests/integration/simulationskern/`. Die headless-Referenz kann zusätzlich unter `tests/integration/simulationskern/` laufen.
- **Abhängig vom Host-Epic:** Der Web-Build und das Preset `testbau` entstehen dort; ohne sie bleibt nur der Headless-Teil prüfbar. Der Lauf auf dem iPhone ist Handarbeit und zählt als Personenzeit (Schätzung, Zeile „Personenzeit je Story“).
- Die Prüfsumme geht als Text, nie als JSON-Zahl, in das Ergebnis-JSON.
- Der Golden-Run belegt auch die `Dictionary`-Reihenfolge und die 64-Bit-Breite von `int` am echten Kern erneut.

---

## Out of Scope

- Story 044, 045: Leistungsmessungen
- Host-Epic: Web-Export und Preset

---

## Files

- `tests/integration/web/golden_run_headless_test.gd`
- `tests/integration/web/golden_run_ergebnis.schema.json`
- `tests/web/golden_run_szene.tscn` (Testgerüst-Szene, nur im Preset `testbau`)
- `tests/web/golden_run_szene.gd` (Skript der Szene)
- `tests/support/golden_run.gd` (gemeinsame Rechnung für Test und Szene)
- `tests/fixtures/simulationskern/golden_seeds.json` (drei feste Seeds als Text)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/web/golden_run_headless_test.gd` OR playtest doc — must exist and pass; Browser-Ergebnisse als Ergebnis-JSON in `production/qa/evidence/`

**Status**: [x] Headless-Teil grün (`tests/integration/web/golden_run_headless_test.gd`, 9 Tests). [ ] Browser-Ergebnisse: die Läufe vom 2026-12-15 (`simulationskern-golden-run-{headless,chrome,safari}.json`) sind ENTWERTET (alte Rechnung, siehe Completion Notes) und müssen neu laufen.

---

## Dependencies

- Depends on: `story-012-sz-standardszenario-fixture.md`, `story-023-nachholen-in-scheiben.md`; fachlich `production/epics/host/EPIC.md` (Web-Build, Preset `testbau`)
- Unlocks: `story-044-messung-nachholen-und-scheibe.md`

## Completion Notes (Teilstand, Status bleibt In Progress)
**Stand**: 2026-12-14
**Headless belegt**: AC-49 (Sonde 2^62 + (2^62 − 1) = 9223372036854775807, MurmurHash3-Vektoren, Bereichsgrenzen) und der Headless-Teil von AC-50 (je Seed zwei frische Läufe mit gleicher Prüfsumme, E = 0, System-Zähler 0, Ergebnis-JSON mit Prüfsumme als Text, Form nach Schema).
**Offen (AC-49 und AC-50)**: Chrome über Playwright gegen den Web-Build (Host-Epic, Preset `testbau`) und Safari am iPhone. Ergebnis-JSON beider Browser fehlen in `production/qa/evidence/`. Szene `tests/web/golden_run_szene.tscn` druckt die Zeile `GOLDEN_RUN_JSON`; der Ladeweg im Browser ist ungetestet.
**Keine Referenzwerte festgeschrieben**: schiffe/015 und simulationskern/058 (Folgeplan nach Kommandos) können die Ereignisfolge und damit die Prüfsumme verschieben. Der Test vergleicht nur Wiederholbarkeit; der Vergleich Headless gegen Browser läuft über die Ergebnis-JSON.
**Befund**: Die drei Seeds liefern dieselbe Prüfsumme, weil die Testsysteme nicht würfeln und der Seed nicht in der Summe steht (GDD: Seed ist Eingabe). AC-50 unterscheidet die Seeds erst mit echten Systemen, die den Zufall ziehen.
**Eigene Entscheidungen**: Rückstand 0 erzwingt je Sprung das Nachholen; Kern mit zusätzlichem System `wirtschaft` (`test_kommando_b`), weil `SzFabrik.sz_bauen` es nicht anmeldet; Zielzeit 90 000 s.
**Reviewed by**: self, no independent review

## Completion Notes (2026-12-15, Befund geprüft und behoben, Status bleibt In Progress)
**Befund**: Alle drei Seeds lieferten 1189712182773864908 und `system_zaehler` war `{}`. Beides war ein Fehler und entwertet die Läufe vom 2026-12-15:
1. `system_zaehler`: `GoldenRun.lauf` fragte `has_method(&"fehler_wert")`. Kein Fachsystem hat diese Methode, der Zähler heißt `fehlerzaehler()` (ADR-0005, ADR-0008 §4/§5). Die Prüfung „alle System-Zähler = 0" war leer. Behoben: je System `fehlerzaehler()`; das Ergebnis nennt jetzt alle 9 Stellen der Systemordnung.
2. Seed: `welt_seed_setzen` erreichte den Kern, aber kein Testsystem zog Zufall, und der Seed steht bewusst nicht in der Prüfsumme (Eingabe, `Kern.abschnitte_schreiben`). Die Seeds waren ununterscheidbar; ein Seed-Fehler wäre nie aufgefallen. Behoben: das Testsystem `identitaet` im Lauf trägt am Ende `kern.zufall_ziehen(1, 1, 0)` als Zustandswert in seinem Abschnitt, damit hängt die Summe am Seed.
**Tests (zuerst rot, dann grün)**: `test_system_zaehler_nennt_jedes_system_der_ordnung`, `test_seed_erreicht_den_lauf_und_aendert_die_pruefsumme`. Gesamtsuite 3195 Tests, 0 Fehler, Exit 0.
**Neue Headless-Referenz** (Szene headless, E 0, alle Zähler "0"): Seed 1 = 2300200898415983591; Seed 20261213 = 2539061654195117746; Seed 4294967295 = 599065849719620370. Rohdatei: `/tmp/claude-1000/s/404529434412/scratchpad/golden-headless-neu.json` (nicht nach `production/qa/evidence/` kopiert; Koordinator übernimmt).
**Offen für Complete (AC-49, AC-50)**: Neulauf headless (Evidence-JSON ersetzen), Chrome über Playwright, Safari am iPhone; Vergleich je Seed gegen die neue Referenz. Chrome und Safari stimmen mit der neuen Referenz nicht überein, solange sie nicht neu gelaufen sind.
**Weiter offen**: keine festgeschriebenen Referenzwerte in der Fixture (schiffe/015, simulationskern/058 können die Folge verschieben).
**Reviewed by**: self, no independent review
