# Story 006: Doubles `EG-Double` und `FN-Double` und Fixtures für die Integrationstests

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Acceptance Criteria: Testvoraussetzungen)
**Requirement**: `TR-schiffe-???` (Testinfrastruktur ohne eigenes Requirement; sie ist Voraussetzung für die Integrationsstories dieses Epics)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Integrationstests ersetzen Engpass und Fracht durch Doubles; Liniennetz läuft als echtes System. Diese Story baut die Doubles `EG-Double` (Engpass und Grundsätze) und `FN-Double` (Fracht und Nachfrage) als konkrete Unterklassen der API-Basisklassen und die Fixtures: Häfen 1 bis 6, Klassen K und H, Distanzen `W1`, Regeldaten `S1`.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§2 Verzeichnisse, §3 Fakes)
**ADR Decision Summary**: Fakes liegen unter `tests/support/fakes/`, Fixtures unter `tests/fixtures/<system>/`. Ein Fake erbt von der `@abstract`-Basisklasse; `mock()` direkt auf die abstrakte Basisklasse scheitert.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Fakes sind konkrete Unterklassen der abstrakten API-Klassen (`EngpassApi`, `FrachtApi`); `mock(FakeX)` oder `spy(FakeX.new())` gehen, `mock()` auf die abstrakte Basis nicht (ADR-0008, Verification Required 3).

**Control Manifest Rules (this layer)**:
- Required: Testhilfen liegen unter `tests/support/` und werden nie von `src/` geladen
- Required: Fixtures sind Konstantendateien oder Fabrikfunktionen, keine verstreuten Magic Numbers
- Forbidden: Kein Fake mit echter Uhr oder echter Zufallsquelle

---

## Acceptance Criteria

*Aus den Testvoraussetzungen des GDD (`EG-Double`, `FN-Double`, `S1`, `W1`):*

- [x] GIVEN `EG-Double` mit einer Kaizahl je Hafen (Standard 1), WHEN Schiffe nacheinander `kai_anfragen` rufen, THEN antwortet es `am_kai` oder `warten` in Anfragereihenfolge, ruft bei `kai_freigeben` für das nächste wartende Schiff `kai_zugewiesen` und protokolliert `kai_anfragen`, `kai_freigeben` und `kai_verlassen` mit Besitzer, Hafen und Schiff.
- [x] GIVEN `FN-Double` mit voreingestellten Posten je `(hafen, linie, richtung, frei)` (Standard: keine), WHEN `ladung_holen`, `ladung_abgeben`, `ladung_zurueck` oder `linie_bedient` gerufen werden, THEN liefert es die voreingestellten Posten und protokolliert jeden Aufruf mit allen Argumenten.
- [x] GIVEN die Fixtures, WHEN sie gelesen werden, THEN enthalten sie die Häfen 1 bis 6 (Kennung 99 unbekannt), die Klassen K (`kapazitaet` 120, `geschwindigkeit` 1200) und H (300, 1800), die Distanzen `W1` (15 Paare) und die Regeldaten `S1`, und zweimal gebaut sind sie gleich.

---

## Implementation Notes

- Das Szenario `SR` (Besitzer 1 mit K an den Häfen 1, 4, 6 und H an 2, 5; Besitzer 2 mit zwei H an Hafen 5; Tag 0 bis Tag 6) liefert Story 031; hier entstehen nur die Bausteine.
- `FN-Double` im Szenario `SR` liefert 20 TEU je Anfrage (höchstens `frei`) mit dem nächsten Hafen der Richtung als Ausstiegshafen; das ist ein einstellbarer Modus des Doubles.
- Die Basisklassen `EngpassApi` und `FrachtApi` entstehen in den Epics `engpass` und `fracht`; bis dahin ist diese Story auf deren Schnittstelle angewiesen (siehe Dependencies).

---

## Out of Scope

- Story 031: das Standardszenario `SR` selbst
- Epic `engpass`, Epic `fracht`: die echten Systeme

---

## Files

- `tests/support/fakes/engpass_double.gd`
- `tests/support/fakes/fracht_double.gd`
- `tests/fixtures/schiffe/schiffe_fixture.gd`
- `tests/unit/schiffe/schiffe_doubles_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_doubles_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_doubles_test.gd` angelegt, 10 Tests, einzeln gelaufen: 10/10 grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` (`EngpassApi`), `production/epics/fracht/story-002-modulgeruest-und-api.md` (`FrachtApi`), `production/epics/weltdaten/story-002-fixture-welt-mini.md`, `production/epics/weltdaten/story-007-welt-leser.md` (Fixture-Welt, Leser), `production/epics/simulationskern/story-009-fakes-uhr-scheibe-sichtbarkeit.md`, `production/epics/simulationskern/story-010-fake-speicher.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md` (Fakes und Fixture-Muster)
- Unlocks: alle Integrationsstories dieses Epics ab Story 015
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Das Fake- und Fixture-Muster legen die Kern-Stories 009, 010 und 011 fest. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `engpass` ist auf `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` eingeengt. Diese Story braucht nur die Schnittstelle `EngpassApi`, denn das `EG-Double` ist eine konkrete Unterklasse davon. Das ganze Epic enthielt Stories, die selbst auf Stories dieses Epics warten (Engpass Story 004 auf Story 006, Engpass Story 025 auf Story 017), und schloss damit Zyklen über Epic-Grenzen. Aus demselben Grund ist die Abhängigkeit auf das ganze Epic `fracht` auf dessen API-Story eingeengt, denn Fracht Story 019 wartet auf das ganze Epic `engpass` und damit auf Engpass Story 004, die auf diese Story wartet.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Das Fixture-Muster der Mini-Welt liefert Weltdaten-Story 002, den Leser Story 007; die Fixture `W1` baut diese Story selbst. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Completed**: 2026-12-14 (Sprint 15, Bahn S, S15-13)

- AC-1: `test_ac1_antworten_in_anfragereihenfolge_und_zuweisung`, `test_ac1_kaizahl_je_hafen_und_standard`, `test_ac1_protokoll_mit_besitzer_hafen_schiff`
- AC-2: `test_ac2_voreingestellte_posten_und_protokoll`, `test_ac2_abgeben_zurueck_bedient_protokolliert`, `test_ac2_standard_ohne_posten`, `test_modus_sr_20_teu_hoechstens_frei_naechster_hafen` (Modus SR)
- AC-3: `test_ac3_fixture_haefen_klassen_distanzen`, `test_ac3_regeldaten_s1_wie_datei`, `test_ac3_zweimal_gebaut_gleich`
- Eigene Entscheidungen (gehalten): Besitzer im Protokoll = `Kennungen.besitzer_von(quelle)`; `kai_zugewiesen` geht an eine per `schiffe_setzen` gesetzte `SchiffeApi` und wird zusätzlich in `zuweisungen` geführt; FN-Double im Modus SR liefert leer, wenn es keinen nächsten Hafen der Richtung gibt (Wendehafen); Voreinstellung geht dem Modus SR vor; Posten werden als Kopien geliefert und protokolliert; Fixture baut `welt` aus `WeltMini.daten()` mit eigenen Häfen (alle Region 1, `start_kais` 1), `W1` 1-2 = 100 sm (GDD); `S1` als Konstanten, im Test gegen `regeldaten_s1.json` geprüft.
- Offen: Nicht-Test-Pfade (`PruefErgebnis.new()` in `kais_setzen_pruefen`) liefern Standardwerte; echtes Verhalten kommt mit den Integrationsstories.
