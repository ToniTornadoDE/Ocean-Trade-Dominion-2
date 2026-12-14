# Story 003: Testgerüst: `EV-R0`, `FN-Double` und Test-Seams

> **Epic**: Ereignisse (klein)
> **Status**: Ready
> **Layer**: Feature
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] `EV-R0` (Fixture aus Story 001, hier wiederverwendet und für die Ablauf-Tests eingebunden) enthält: Startliste der Anlässe, `vorlauf_s` 176 400, `nachlauf_s` 259 200, `ereignis_takt_s` 86 400, `streu_pm` 500, `f_schritt` 50, `d_schritt` 21 600, `horizont_s` 172 800; kum bei G = 100: ernte 10, hafenmesse 35, hafenstreik 60, handelsabkommen 70, sturmsaison 90, zollstreit 100.
- [ ] `FN-Double` protokolliert jeden Aufruf `nachfrage_faktor(hafen, faktor_pm, dauer_s)` mit Sekunde und Phase und nimmt jeden Aufruf an, außer ein Test schaltet die Ablehnung ein.
- [ ] Seams im Testbau: `ereignisse_setzen(k, naechste_planung, liste, F)`, Lesezugriff auf k, F und die eigenen Einträge im Terminkalender, ein Schalter „`ereignis_planen` aus“, der nur in einem Test-Fork wirkt.
- [ ] Die Tests nutzen `FN-Welt12` und `ZW-Stub` aus Fracht und Nachfrage ohne Kopie und die einstellbare Höchstzahl je Sekunde aus dem Kern-Seam.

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

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: Smoke-Check bestanden; die Fixtures laden in einem Rauchtest unter `tests/unit/ereignisse/ereignisse_fixtures_test.gd`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`, `production/epics/simulationskern/story-017-terminkalender-und-sekundengrenze.md`, `production/epics/ereignisse/story-002-modulhuelle-api-und-anmeldung.md`
- Unlocks: `production/epics/ereignisse/story-004-formeln-index-und-hafenwahl.md`, `production/epics/ereignisse/story-005-formeln-anlass-faktor-abstand.md`, `production/epics/ereignisse/story-006-zustandsabschnitt-schreiben-lesen.md`, `production/epics/ereignisse/story-016-integration-nachweis-und-prognose.md`
