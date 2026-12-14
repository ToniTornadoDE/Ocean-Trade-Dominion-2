# Story 003: Testgerüst: `EV-R0`, `FN-Double` und Test-Seams

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Acceptance Criteria, „Testvoraussetzungen“)
**Requirement**: `TR-ereignisse-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Logic-ACs brauchen gemeinsame Testdaten, Doubles und Seams. `FN-Welt12` und der `ZW-Stub` kommen aus Fracht und Nachfrage und werden mitbenutzt. Neu sind die Regeldaten `EV-R0`, der `FN-Double` für `nachfrage_faktor` und die Seams dieses Systems.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fakes, Test-Seams); ADR-0005 (§1, `testbau`)
**ADR Decision Summary**: gdUnit4 headless; Fakes statt echter Nachbarn in Logic-Tests; Test-Seams nur im Testbau, nie im Spielerbetrieb erreichbar.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Seams nur hinter `KernEinstellungen.testbau`; gdUnit4 läuft headless mit `--ignoreHeadlessMode`.

**Control Manifest Rules (this layer)**:
- Required: Fixtures als Dateien, nicht als Zahlen im Testcode (Ausnahme: Grenzwerte)
- Forbidden: Seams im Spielerbetrieb; Zufall oder Zeit in Tests
- Guardrail: Tests deterministisch und unabhängig von der Reihenfolge

---

## Acceptance Criteria

*Aus den Testvoraussetzungen von `design/gdd/ereignisse.md`; diese Story hat kein nummeriertes GDD-AC:*

- [x] `EV-R0` (Fixture aus Story 001, hier wiederverwendet und für die Ablauf-Tests eingebunden) enthält: Startliste der Anlässe, `vorlauf_s` 176 400, `nachlauf_s` 259 200, `ereignis_takt_s` 86 400, `streu_pm` 500, `f_schritt` 50, `d_schritt` 21 600, `horizont_s` 172 800; kum bei G = 100: ernte 10, hafenmesse 35, hafenstreik 60, handelsabkommen 70, sturmsaison 90, zollstreit 100.
- [x] `FN-Double` protokolliert jeden Aufruf `nachfrage_faktor(hafen, faktor_pm, dauer_s)` mit Sekunde und Phase und nimmt jeden Aufruf an, außer ein Test schaltet die Ablehnung ein.
- [x] Seams im Testbau: `ereignisse_setzen(k, naechste_planung, liste, F)`, Lesezugriff auf k, F und die eigenen Einträge im Terminkalender, ein Schalter „`ereignis_planen` aus“, der nur in einem Test-Fork wirkt.
- [x] Die Tests nutzen `FN-Welt12` und `ZW-Stub` aus Fracht und Nachfrage ohne Kopie und die einstellbare Höchstzahl je Sekunde aus dem Kern-Seam.

---

## Implementation Notes

- Den `ZW-Stub` nicht neu bauen; er ist eine reine Funktion von (`quelle`, Ereignisart, Index) und protokolliert jeden Aufruf.
- Der Schalter „`ereignis_planen` aus“ muss im Hauptverlauf wirkungslos bleiben (AC-26c braucht ihn nur im zweiten Fork).

---

## Out of Scope

- Story 012: Testvektor mit echtem `zufall_wert` (AC-7)

---

## Files

- `tests/fixtures/ereignisse/fn_double.gd`
- `src/systeme/ereignisse/ereignisse_seams.gd`
- `tests/unit/ereignisse/ereignisse_fixtures_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: Smoke-Check bestanden; die Fixtures laden in einem Rauchtest unter `tests/unit/ereignisse/ereignisse_fixtures_test.gd`

**Status**: [x] Created, 10 Tests grün (`tests/unit/ereignisse/ereignisse_fixtures_test.gd`)

---

## Dependencies

- Depends on: `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`, `production/epics/simulationskern/story-017-terminkalender-und-sekundengrenze.md`, `production/epics/ereignisse/story-002-modulhuelle-api-und-anmeldung.md`
- Unlocks: `production/epics/ereignisse/story-004-formeln-index-und-hafenwahl.md`, `production/epics/ereignisse/story-005-formeln-anlass-faktor-abstand.md`, `production/epics/ereignisse/story-006-zustandsabschnitt-schreiben-lesen.md`, `production/epics/ereignisse/story-016-integration-nachweis-und-prognose.md`

---

## Completion Notes (dev-story, 2026-12-14)

**ACs** (alle durch `tests/unit/ereignisse/ereignisse_fixtures_test.gd`):
- EV-R0: `test_ev_r0_traegt_kopf_schritte_und_horizont`, `test_ev_r0_startliste_hat_kum_bei_g_100` (kum 10, 35, 60, 70, 90, 100).
- FN-Double: `test_fn_double_protokolliert_mit_sekunde_und_phase_und_nimmt_an`, `test_fn_double_lehnt_nur_auf_schalter_ab_und_protokolliert_trotzdem`.
- Seams: `test_seams_wirken_im_testbau`, `test_seams_sind_ohne_testbau_wirkungslos`, `test_planen_aus_wirkt_nur_im_fork`, `test_eigene_eintraege_im_terminkalender`.
- Mitbenutzung: `test_mitbenutzte_fixtures_fn_welt12_und_zw_stub` (ohne Kopie), `test_hoechstzahl_je_sekunde_kommt_aus_dem_kern_seam`.

**Eigene Entscheidungen**
- `EreignisseSeams` ist ein eigenes Objekt (nicht in `Ereignisse`), weil `Ereignisse` bis Story 006 keinen Zustand (k, Planung, Liste) hat. Es hält die Vorgaben; Story 006/007 verdrahten es mit dem Modul. Jeder Setzer wirkt nur mit `KernEinstellungen.testbau`; "ereignis_planen aus" wirkt nur mit `im_fork = true`.
- `EV-R0` (`ev_r0.json`) bleibt unverändert aus Story 001; `horizont_s` 172 800 ist die Vorgabe `WeltSchema.HORIZONT_S_VORGABE`.
- `EvFnDouble` neben dem Engpass-`FN-Double` (anderer Zweck: dort Lesesicht, hier `nachfrage_faktor`); Sekunde und Phase setzt der Test.

**Offen**
- Die Höchstzahl-Probe ist schwach: `Kern.ereignisse_je_sekunde_setzen` hat keinen Lesezugriff; geprüft ist nur, dass der Seam aufrufbar ist. Wirkung belegen die Stories 010 und 014.
- Lesezugriff auf die Ereignisliste im Zustand (nicht nur die gesetzte Vorgabe) folgt mit Story 006.
- Gesamtsuite: fremde Parse-Fehler (Bahn H `tests/integration/host/host_anmeldungen_test.gd`, Bahn N `tests/unit/liniennetz/liniennetz_lage_stillstand_test.gd`, `LageGrund` nicht deklariert) lassen `run-tests.sh` mit 105 enden. Ohne diese beiden Ordner: 1997 Tests, 0 Fehler.
