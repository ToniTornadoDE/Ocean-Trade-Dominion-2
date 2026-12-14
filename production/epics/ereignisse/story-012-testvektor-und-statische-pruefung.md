# Story 012: Testvektor mit echtem `zufall_wert` und statische Prüfung

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rule 11; Formulas; AC-7; Open Questions 5 und 6)
**Requirement**: `TR-ereignisse-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

AC-7 prüft alle Formeln mit dem echten `zufall_wert` gegen einen Testvektor. Den Vektor gibt es noch nicht (Open Question 5). Er wird mit der Referenz `prototypes/simulationskern-spike-2026-11-09/referenz.py` und dem festen Welt-Seed der Spike-Fixture erzeugt und als Fixture abgelegt. Die statische Prüfung (Open Question 6) scannt `src/systeme/ereignisse/`; der Kern-Scan deckt nur `src/kern/`.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Ganzzahl-Pflicht, `zufall_wert`); ADR-0008 (Fließkomma-Scan)
**ADR Decision Summary**: Zufall ist eine zustandslose Funktion mit festen Testvektoren; Architektur-Scans finden 0 Fließkomma, 0 Wanduhr, 0 freien Zufall.
**ADR Version**: 2026-12-13 (ADR-0001), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Suchmuster wie im Kern-Scan: `float`, Dezimalliterale, `randi`, `randf`, `RandomNumberGenerator`, `Time.`, `OS.`, `Engine.`, `Node`, Signale, `call_deferred`.

**Control Manifest Rules (this layer)**:
- Required: Testvektoren als Fixture, nicht als Zahlen im Testcode
- Forbidden: Fließkomma und freier Zufall in Fachsystemen
- Guardrail: Scan scheitert nachweislich an einer absichtlich eingefügten Verletzung

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-7** GIVEN `FN-Welt12`, `EV-R0` und den echten `zufall_wert` mit dem festen Welt-Seed der Spike-Fixture, WHEN die Planungen k = 0, 1 und 2 laufen, THEN stimmen die 15 w-Werte und die drei Tupel (Hafen, Anlass, Faktor, Dauer, Abstand) mit dem Testvektor aus dem Spike überein. Bis der Spike die Werte einträgt, ist dieses AC offen.
- [x] **Regel 11 (statisch, Open Question 6)** GIVEN den Quelltext unter `src/systeme/ereignisse/`, WHEN der Scan läuft, THEN findet er keine Fließkomma-Typen oder -Literale, keinen freien Zufall, kein `OS`, `Time`, `Engine`, keinen `Node`, kein Signal und kein `call_deferred`.

---

## Implementation Notes

- Den Vektor mit der Spike-Referenz erzeugen und Herkunft (Seed, Skript, Datum) in der Fixture vermerken; der Testvektor ist ein offener Punkt der GDD, keine ADR-Sperre.
- Den Scan nach dem Muster von Engpass Story 024 bauen.

---

## Out of Scope

- Dynamische Determinismus-Prüfung (Story 014)

---

## Files

- `tests/fixtures/ereignisse/testvektor_k0_k2.json`
- `tests/unit/ereignisse/ereignisse_testvektor_test.gd`
- `tests/unit/ereignisse/ereignisse_statische_pruefung_test.gd`
- `tests/fixtures/ereignisse/testvektor_erzeugen.py` (Zusatz: Erzeugungsskript, damit die Herkunft des Vektors nachvollziehbar ist)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_testvektor_test.gd` und `tests/unit/ereignisse/ereignisse_statische_pruefung_test.gd` — must exist and pass

**Status**: [x] Created, 7 Fälle grün

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-007-weltplan-und-planen.md`, `production/epics/simulationskern/story-003-zufall-wert-und-bereich.md`, `production/epics/simulationskern/story-021-architektur-scan.md`
- Unlocks: keine

---

## Completion Notes

**Completed**: 2026-12-14
**Criteria**: 2/2 passing
**Deviations**: ADVISORY: eine Datei mehr als unter `## Files` (`testvektor_erzeugen.py`, Herkunftsnachweis des Vektors).
**Test Evidence**: `tests/unit/ereignisse/ereignisse_testvektor_test.gd` (3 Fälle) und `tests/unit/ereignisse/ereignisse_statische_pruefung_test.gd` (4 Fälle)
**Reviewed by**: self, no independent review (Phasen aus code-review und story-done selbst gelesen und angewandt)

- AC-7: `test_ac7_planungen_k0_bis_k2_stimmen_mit_dem_testvektor` (15 w-Werte, Indizes 8k + i, Hafen, Anlass, Faktor, Dauer, Abstand, F = 0). Dazu `test_seed_ist_der_feste_welt_seed` und `test_art_id_stimmt_mit_dem_vektor`.
- Regel 11: `test_regel11_quelltext_ohne_verbotene_token`, Schutz `test_scan_deckt_den_ereignisse_quelltext_ab`, Gegenproben `test_gegenprobe_loest_jede_regel_aus` und `test_gegenprobe_trifft_nur_markierte_zeilen`.
- Vektor: `testvektor_k0_k2.json`, erzeugt mit `testvektor_erzeugen.py`. Die w-Werte kommen aus `zufall` in `prototypes/simulationskern-spike-2026-11-09/referenz.py`, die Formeln (Hafenwahl, Anlass nach Gewicht, Faktor, Dauer, Abstand) sind im Skript unabhängig vom GDScript ausgeschrieben. Der GDScript-Code stimmte beim ersten Lauf überein.

## Calls beyond the design
- Welt-Seed 20261213 aus `tests/fixtures/simulationskern/sz_seed.json` als "fester Welt-Seed der Spike-Fixture" (die Spike-Dateien selbst führen keinen festen Seed). Quelle W 12 582 912 (wie in den Tests von Story 007), Art-ID 40, Start S 1 794 096 000. · kept 2026-12-14
- Der Vektor wurde hier aus der Spike-Referenz erzeugt, nicht vom Spike eingetragen (GDD Open Question 5 bleibt in der GDD unverändert; `design/` nicht angefasst). · kept 2026-12-14
- Der Scan nutzt das Muster von Engpass Story 024 ohne die Matrix- und `ab_div`-Teile (nicht gefordert). · kept 2026-12-14
- Ablauf: Der Scan-Test war sofort grün (der Quelltext war schon sauber, die Gegenproben beweisen, dass der Scan auslöst). Der Vektor-Test war im ersten Lauf nur wegen eines Testfehlers rot (Art-ID fehlte in den Test-Regeln); ein reiner roter Lauf vor dem Code ist hier nicht möglich, weil der Code aus Story 007 schon steht.
