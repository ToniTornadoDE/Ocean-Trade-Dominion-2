# Story 002: Testgerüst NW-1 und Doubles des Nachweises

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Acceptance Criteria, Abschnitt „Testvoraussetzungen“)
**Requirement**: `TR-nachweis-011` (Testvoraussetzung für alle Logic-ACs: deterministisch, nur Ganzzahl)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Fast alle Logic-ACs des GDD laufen gegen das Netz NW-1 und gegen sechs Doubles. Diese Story baut Fixture und Doubles, bevor Fachlogik entsteht. Vorhandene Doubles der Nachbar-Epics (`tests/support/`, etwa `TestNachweis`, Brennpunkte- und Wirtschaft-Hilfen) werden wiederverwendet, wo sie die verlangten Felder schon liefern.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fakes, Test-Seams); ADR-0005: Fachsystem-Modulvertrag (§3 `LesesichtRegister`, §7 Lesewege des Nachweises)
**ADR Decision Summary**: Tests laufen headless mit gdUnit4. Doubles sind konkrete Unterklassen der abstrakten Port- und Lesesicht-Klassen, nie `mock()` auf einer abstrakten Klasse. Lesesichten liefern nur Werte oder tiefe Kopien.
**ADR Version**: 2026-12-07 (ADR-0008); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract`-Basisklassen (4.5) lassen sich nicht instanziieren; Doubles überschreiben jede abstrakte Methode mit explizitem `return` (4.7).

**Control Manifest Rules (Feature / Global)**:
- Required: Fixtures als Konstanten-Dateien oder Fabrikfunktionen, keine Magic Numbers in Tests (Ausnahme: Grenzwerttests)
- Forbidden: Zufall, Uhrzeit oder Datei-I/O in Unit-Tests

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (Testvoraussetzungen), auf diese Story zugeschnitten:*

- [ ] **AC-1 Netz NW-1.** GIVEN das Fixture unter `tests/fixtures/nachweis/`, WHEN es geladen wird, THEN ist Besitzer 1 der Spieler und Besitzer 2 die KI-Reederei; der Spieler hat die Linie A = [1, 2] mit Umlauf 43 200 s und die Linie B = [2, 3]; Klasse K hat `betriebskosten_tag` 800 000, Klasse H einen höheren Wert, also `bk_min` = 800 000; die Region R ist für Besitzer 1 noch nicht erschlossen.
- [ ] **AC-2 Regeldaten der Tests.** GIVEN die Testvoraussetzungen, WHEN ein Test die benannten Werte liest (`skala_geld` 100, Schwellen 20/80/200, `fenster_min_s` 21 600, `fenster_max_s` 172 800, `nachweis_fenster_max` 21, `ursache_min_pm` 200, `gew_wz_pm` 1000, `gew_wt_pm` 500, `eingriffe_nachweis_max` 3, `investitionen_nachweis_max` 2, `kontroll_versuche_max` 3, `perioden_max` 14, `erloes_grund` 2 000, `deckel` 9 · 10^15, Messpunkte 3 600, 14 400, 43 200, 86 400, 172 800), THEN kommen sie aus einer Fixture-Datei oder Fabrikfunktion, nicht aus Literalen im Test.
- [ ] **AC-3 Doubles.** GIVEN `Kern-Double`, `WA-Double`, `FN-Double`, `SR-Double`, `LT-Double` und `PG-Double`, WHEN ein Test sie einstellt, THEN liefern sie genau die Felder der Testvoraussetzungen: Kern je Fenster `t_z`, `t_ende`, die Verläufe Haupt, Kontrolle_i und OhneAlle (fertig oder „nicht ermittelt“ mit Grund), Eingriffs-Log mit IDs und Besitzer, Ereignisse Fensterende, Öffnen und Besuchsende; WA je Verlauf und Sekunde `S_v`, `Z_v,p` und `L_v(t)` für erloes, teu und betrieb, jeder Summand einzeln auf 2^63 − 1 stellbar; FN `bestand_wartend` je Verlauf; SR `n_c` je Klasse und `wartezeit_kai_s`; LT Umlauf, Bahn und Zustand Aufgelöst je Linie; PG je Eingriffs-ID `delta` und `erl(Basis)` je erreichtem Messpunkt, ein Eintrag entfernbar.
- [ ] **AC-4 Doubles über das Register.** GIVEN die Lesesicht-Doubles, WHEN sie in ein `LesesichtRegister` eingesetzt werden, THEN kann der Nachweis sie dort über denselben Weg lesen wie die echten Lesesichten (ADR-0005 §3), und ein Selbsttest belegt die eingestellten Werte.

---

## Implementation Notes

- Vorbilder: `production/epics/brennpunkte/story-002-testgeruest-bm1-und-doubles.md`, `production/epics/ereignisse/story-003-testgeruest-fixtures-und-doubles.md`.
- Das `Kern-Double` steuert den Nachweis über die Methoden von `NachweisPort` (Rolle des Kerns); es ersetzt nicht `KernFork`.
- Das `WA-Double` liefert `wert_kumuliert` und `wert_gueltig` mit derselben Signatur wie `WirtschaftLesesicht` (wirtschaft/030), damit der Nachweis dieselbe Leselogik gegen Double und echte Sicht nutzt.
- Das `PG-Double` bildet nur den Lesezugriff des Nachweises auf die Prognose-Ablage nach (siehe Story 012, offener Laufzeitweg).

---

## Out of Scope

- Fachlogik des Nachweises (Stories 003 ff.).

---

## Files

- `tests/fixtures/nachweis/` (neu: NW-1 und Testwerte)
- `tests/support/nachweis/` (neu: Doubles und Aufbauhilfe)
- `tests/integration/nachweis/nachweis_testgeruest_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_testgeruest_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/nachweis/story-005-messwerte-lesen.md`, `production/epics/nachweis/story-010-formeln-fenster-delta-und-basis.md` und die übrigen Logic-Stories des Epics
