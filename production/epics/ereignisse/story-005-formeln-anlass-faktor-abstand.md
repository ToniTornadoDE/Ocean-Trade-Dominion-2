# Story 005: Formeln `anlass_wahl`, `faktor_dauer` und `abstand_plan`

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rule 5; Formulas `anlass_wahl`, `faktor_dauer`, `abstand_plan`)
**Requirement**: `TR-ereignisse-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Anlass wird nach Gewicht über die kumulierten Gewichte in Schlüsselreihenfolge gezogen. Faktor und Dauer liegen gleichverteilt auf dem Raster ihres Anlasses. Der Abstand zur nächsten Planung liegt gleichverteilt in `[a_lo, a_hi]` um `ereignis_takt_s`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag; ADR-0004 (Regeldaten als Quelle der Werte)
**ADR Decision Summary**: Reine Ganzzahl-Funktionen über Regeldaten; keine Werte im Code.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Produkte w · n < 2^32 · 2^18 bleiben im 64-Bit-`int`.

**Control Manifest Rules (this layer)**:
- Required: Werte aus den Regeldaten (data-driven)
- Forbidden: Fließkomma, Division mit Rest außerhalb der Formeln
- Guardrail: konstante Kosten

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-3** GIVEN `EV-R0` mit G = 100, WHEN die Anlasswahl mit w_a rechnet, THEN gilt die Tabelle in AC-3 der GDD: 2 555 591 991 → r 59 hafenstreik; 0 → ernte; 429 496 729 → ernte; 429 496 730 → hafenmesse; 2 576 980 377 → hafenstreik; 2 576 980 378 → handelsabkommen; 2^32 − 1 → r 99 zollstreit.
- [x] **AC-4** GIVEN `EV-R0`, aber `handelsabkommen` mit Gewicht 0 (G = 90), WHEN die Anlasswahl mit w_a 2 863 311 531 (r = 60) und 2 863 311 530 (r = 59) rechnet, THEN ist das Ergebnis `sturmsaison` bzw. `hafenstreik`. Über 1000 Rückfallwerte des `ZW-Stub` wird `handelsabkommen` nie gezogen.
- [x] **AC-5** GIVEN den Anlass `hafenstreik` (500 bis 700 in 50; 86 400 bis 216 000 in 21 600), WHEN Faktor und Dauer gezogen werden, THEN: w_f 1 234 567 890 → 550, 0 → 500, 2^32 − 1 → 700; w_d 3 000 000 000 → 172 800, 0 → 86 400, 2^32 − 1 → 216 000. Ein Testanlass mit f_min = f_max = 600 ergibt für jedes w_f 600.
- [x] **AC-6** GIVEN `ereignis_takt_s` 86 400 und `streu_pm` 500 (a_lo 43 200, a_hi 129 600, n 86 401), WHEN der Abstand mit w_t gezogen wird, THEN: 3 000 000 000 → 103 550, 0 → 43 200, 2^32 − 1 → 129 600. Mit `streu_pm` 0 ist `abstand_s` für jedes w_t 86 400.

---

## Implementation Notes

- r = `floor(w_a · G / 2^32)`; gewählt wird der erste Anlass mit r < kum. Ein Anlass mit Gewicht 0 hat kum gleich dem Vorgänger und kann nie getroffen werden.
- Faktor = f_min + f_schritt · `floor(w_f · n_f / 2^32)` mit n_f = (f_max − f_min) / f_schritt + 1; Dauer analog.

---

## Out of Scope

- Story 010: Verteilung über 2000 Planungen (AC-13)

---

## Files

- `src/systeme/ereignisse/formeln/ereignis_formeln.gd`
- `tests/unit/ereignisse/ereignisse_formel_anlass_faktor_abstand_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_formel_anlass_faktor_abstand_test.gd` — must exist and pass

**Status**: [x] Created, 7 Tests grün

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-001-regeldaten-laden-und-pruefen.md`, `production/epics/ereignisse/story-003-testgeruest-fixtures-und-doubles.md`
- Unlocks: `production/epics/ereignisse/story-007-weltplan-und-planen.md`

## Completion Notes

**Abgeschlossen**: 2026-12-14 | **Kriterien**: 4/4 | **Verdikt**: COMPLETE WITH NOTES
**Test Evidence**: `tests/unit/ereignisse/ereignisse_formel_anlass_faktor_abstand_test.gd` (7 Tests, grün; vorher rot mit Exit 105)
**Reviewed by**: `/code-review` nach SKILL.md, Selbstprüfung ohne Agent (kein lead-programmer-Lauf)

- `EreignisFormeln` neu: `anlass_wahl(w_a, regeln, fehler) -> int` (Index in Schlüsselreihenfolge, `KEIN_ANLASS` -1 bei G = 0 mit Fehlerzähler), `faktor_pm(w_f, anlass, fehler)`, `dauer_s(w_d, anlass, fehler)`, `abstand_s(w_t, takt_s, streu_pm, fehler)`. Intern `_stufe` für Faktor und Dauer.
- AC-3 bis AC-6 je mit eigenem Test (Tabellen, Gewicht 0 über 1000 ZwStub-Rückfallwerte, f_min = f_max, streu_pm 0).
- Hinweis: Gesamtsuite Exit 105 wegen fremder Bahn H (`tests/unit/host/host_drosselung_akku_test.gd`: `HostAkku` unbekannt). Eigene Tests und Story 004 einzeln grün.
- Advisory: `anlass_wahl` kopiert je Schleife `regeln.anlass(i)` (6 Anlässe, ein Aufruf je Planung); unkritisch.

## Calls beyond the design
- none beyond the design (Rückgabeform `int`-Index und `KEIN_ANLASS` sind Codeaufbau, kein Spielerwert)
