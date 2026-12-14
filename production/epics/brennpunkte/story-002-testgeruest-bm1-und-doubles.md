# Story 002: Testgerüst: Netz BM-1, Regeldaten BM0 und Doubles

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] GIVEN das Fixture BM-1, WHEN es geladen wird, THEN gibt es die Häfen 1 bis 6, die Kennung 99 ist unbekannt, und die Klassen K (120) und H (300) stehen bereit. Besitzer 1 hat A = [1, 2] (`quelle` 11), B = [2, 3] (12), C = [3, 4] (13), D = [2, 5] (14); Besitzer 2 hat N = [5, 6] (21). Jede Linie hat Stufe 3, 2 zugeteilte K, Bedarf 3, 1 freies Schiff, Lage `im_takt` und Standard-Grundsätze.
- [ ] GIVEN `BM0`, `R1`, `S1`, `E0` und `eingriffe_nachweis_max` 3, WHEN die Regeldaten gelesen werden, THEN liefern sie die Werte der Testvoraussetzungen.
- [ ] GIVEN die Doubles `EG-Double`, `LT-Double`, `SR-Double`, `FN-Double`, `Kern-Double`, `Prognose-Double` und `WA-Double`, WHEN ein Test sie einstellt, THEN liefern sie genau die Felder der Testvoraussetzungen. Jedes Kommando-Double hat einen einstellbaren Prüfungsausgang und protokolliert jeden Aufruf von `kommando_pruefen`.
- [ ] GIVEN das `Kern-Double`, WHEN ein Test Zustand, Log des Besuchs, Besuchsgrenze und Fensterzählung setzt, THEN liest Brennpunkte sie nur über `LesesichtPort.kern_status()` und `log_lesen` sowie über `KommandoPort.kommando_pruefen`.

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
- `tests/integration/brennpunkte/brennpunkte_testgeruest_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/brennpunkte/brennpunkte_testgeruest_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-001-regeldaten-klasse-b-pruefen.md`, `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`, `production/epics/schiffe/story-006-doubles-und-fixtures-fuer-integration.md`, `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`, `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`
- Unlocks: `production/epics/brennpunkte/story-003-formel-wartend-hl-und-frachtberg.md`
