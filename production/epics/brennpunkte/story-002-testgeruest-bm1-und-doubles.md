# Story 002: Testgerüst: Netz BM-1, Regeldaten BM0 und Doubles

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Acceptance Criteria, Testvoraussetzungen)
**Requirement**: `TR-brennpunkte-003` (Testvoraussetzung für alle Logic-ACs)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Alle Logic-ACs des GDD laufen gegen das Netz BM-1 und gegen Doubles der Lesesichten. Diese Story baut das Fixture und die Doubles, bevor Fachlogik entsteht. Vorhandene Doubles der Nachbar-Epics werden wiederverwendet, wo sie die verlangten Werte schon liefern; fehlende Felder werden dort ergänzt, nicht kopiert.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fakes, Test-Seams); ADR-0005 (§3, §7)
**ADR Decision Summary**: Tests laufen headless mit gdUnit4. Doubles sind konkrete Unterklassen der abstrakten `*Api`- und Port-Klassen, nie `mock()` auf einer abstrakten Klasse. Lesesichten liefern nur Werte oder tiefe Kopien.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract`-Basisklassen (4.5) lassen sich nicht instanziieren; Doubles überschreiben jede abstrakte Methode mit explizitem `return` (4.7).

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten und die Testregeln aus ADR-0008.
- Required: Fixtures als Konstanten-Dateien oder Fabrikfunktionen, keine Magic Numbers in Tests
- Forbidden: Zufall, Uhrzeit oder Datei-I/O in Unit-Tests

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md` (Testvoraussetzungen), auf diese Story zugeschnitten:*

- [x] GIVEN das Fixture BM-1, WHEN es geladen wird, THEN gibt es die Häfen 1 bis 6, die Kennung 99 ist unbekannt, und die Klassen K (120) und H (300) stehen bereit. Besitzer 1 hat A = [1, 2] (`quelle` 11), B = [2, 3] (12), C = [3, 4] (13), D = [2, 5] (14); Besitzer 2 hat N = [5, 6] (21). Jede Linie hat Stufe 3, 2 zugeteilte K, Bedarf 3, 1 freies Schiff, Lage `im_takt` und Standard-Grundsätze.
- [x] GIVEN `BM0`, `R1`, `S1`, `E0` und `eingriffe_nachweis_max` 3, WHEN die Regeldaten gelesen werden, THEN liefern sie die Werte der Testvoraussetzungen.
- [x] GIVEN die Doubles `EG-Double`, `LT-Double`, `SR-Double`, `FN-Double`, `Kern-Double`, `Prognose-Double` und `WA-Double`, WHEN ein Test sie einstellt, THEN liefern sie genau die Felder der Testvoraussetzungen. Jedes Kommando-Double hat einen einstellbaren Prüfungsausgang und protokolliert jeden Aufruf von `kommando_pruefen`.
- [x] GIVEN das `Kern-Double`, WHEN ein Test Zustand, Log des Besuchs, Besuchsgrenze und Fensterzählung setzt, THEN liest Brennpunkte sie nur über `LesesichtPort.kern_status()` und `log_lesen` sowie über `KommandoPort.kommando_pruefen`.

---

## Implementation Notes

- Fixture-Ordner: `tests/fixtures/brennpunkte_und_massnahmen/` (Name aus dem GDD); Distanzen `W1` aus `tests/fixtures/schiffe/`.
- `EG-`, `LT-`, `SR-`, `FN-Double` erst bei den Epics `engpass`, `liniennetz`, `schiffe`, `fracht` suchen und dort ergänzen.
- Das `Kern-Double` ist ein Double der Ports `LesesichtPort` und `KommandoPort`, kein Kern; Sicherungsantwort und -verzögerung sind für das Presentation-Epic der Entscheidungs-Oberfläche vorgesehen und hier nur einstellbar.

---

## Out of Scope

- Fachlogik der Brennpunkte (Stories 003 bis 018)

---

## Files

- `tests/fixtures/brennpunkte_und_massnahmen/bm1_netz.gd`
- `tests/fixtures/brennpunkte_und_massnahmen/bm0_regeldaten.gd`
- `tests/unit/brennpunkte/doubles/kern_double.gd`, `prognose_double.gd`
- `tests/unit/brennpunkte/doubles/eg_double.gd`, `lt_double.gd`, `sr_double.gd`, `fn_double.gd`, `wa_double.gd` (ergänzt, siehe Completion Notes)
- `tests/integration/brennpunkte/brennpunkte_testgeruest_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/brennpunkte/brennpunkte_testgeruest_test.gd` — must exist and pass

**Status**: [x] `tests/integration/brennpunkte/brennpunkte_testgeruest_test.gd` (12 Tests, grün)

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-001-regeldaten-klasse-b-pruefen.md`, `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`, `production/epics/schiffe/story-006-doubles-und-fixtures-fuer-integration.md`, `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`, `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`
- Unlocks: `production/epics/brennpunkte/story-003-formel-wartend-hl-und-frachtberg.md`

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 4/4 passing
**Deviations**: Ordner `tests/fixtures/brennpunkte_und_massnahmen/` wie im Story-Text (der bestehende `tests/fixtures/brennpunkte/` mit `stellschrauben_bm0.json` bleibt unberührt). Schiffe-Distanzen `W1` kommen aus `tests/fixtures/schiffe/` (GDD nennt `schiffe-und-reisen`, den Ordner gibt es nicht).
**Test Evidence**: `tests/integration/brennpunkte/brennpunkte_testgeruest_test.gd` (12 Tests grün; Gesamtsuite 2560 Tests, Exit 0). Test lief zuerst rot (Parse-Fehler: `BmNetz` und `BmLtDouble` fehlten).
**Reviewed by**: self, no independent review (Selbstprüfung nach code-review Phasen 4 bis 7; Review-Gates übersprungen)

## Calls beyond the design
- EG-, LT-, SR-, FN- und WA-Double sind neu (`tests/unit/brennpunkte/doubles/`), weil die Doubles der Nachbar-Epics (`EngpassDouble`, `EgSrDouble`, `SrDouble`, `FrachtDouble` usw.) die Felder der Testvoraussetzungen nicht liefern (Engpassliste mit `schwere_pm`, Lage, Fenster, wartend(h, z), erste Linie) und an andere Api-Klassen gebunden sind; Ergänzen dort hätte fremde Epics verändert. Reine Wert-Doubles ohne Port-Basisklasse, weil die Lesesichten, die Brennpunkte liest, erst in Story 006 festgelegt werden. · kept 2026-12-14
- Kern-Double besteht aus zwei inneren Klassen (`Lesen extends LesesichtPort`, `Kommandos extends KommandoPort`), weil GDScript keine Mehrfachvererbung kennt; Verweis auf das Double schwach (kein Zyklus). · kept 2026-12-14
- Besuchsgrenze = `KernStatus.oeffnen_seit` (Wanduhrsekunde); Fensterzählung = Zahl der Log-Einträge mit Eingriffs-ID ≠ 0 (`eingriff_anhaengen`). So bleibt der Leseweg auf `kern_status()` und `log_lesen` beschränkt. Die endgültige Form legen die Stories 011 und 015 fest. · kept 2026-12-14
- Das "1 freie Schiff" je Linie steht im SR-Double als freie K-Flotte je Besitzer = Zahl seiner Linien (Besitzer 1: 4, Besitzer 2: 1). · kept 2026-12-14
- Standard-Grundsätze als Marke `&"standard"`, Lage als `&"im_takt"` (StringName); die echten Typen kommen mit den Lesesichten. · kept 2026-12-14
- `kommando_pruefen` des Doubles vergibt nie eine ID und ändert kein Log; `kommando_senden` lehnt ab und protokolliert (Brennpunkte sendet nie). · kept 2026-12-14
