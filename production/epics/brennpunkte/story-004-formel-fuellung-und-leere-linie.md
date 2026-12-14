# Story 004: Formel `fuellung_pm` und Befund „leere Linie“

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Formulas `leere_linie`; Edge Case „Füllung pendelt“; AC-3)
**Requirement**: `TR-brennpunkte-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`fuellung_pm = rund_div(1000 * Σ ladung_teu, Σ kapazitaet)` über die Schiffe der Linie im Zustand Fahrt auf einem Abschnitt der Linie, ohne Überführung und ohne `ausscheidend`. Leere Linie liegt vor, wenn `n_fahrt >= leer_min_schiffe`, `fuellung_pm < leer_schwelle_pm` und an keinem Hafen der Linie `wartend_hl >= frachtberg_teu` gilt. Die Wartebedingung nutzt die rohe Schwelle, nicht die Brennpunktliste. Unter `leer_min_schiffe` gibt es keine Aussage und keine Division.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3); ADR-0001 (Ganzzahl-Pflicht)
**ADR Decision Summary**: Berechnete Lesesichten sind reine, ganzzahlige Funktionen des Snapshots ohne Historie und ohne Wirkung.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten.
- Required: Ganzzahlen, `rund_div`; keine Historie
- Forbidden: Fließkomma; Division ohne Vorbedingung `n_fahrt >= leer_min_schiffe`

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-3** GIVEN Linie C mit den Schiffen der GDD-Tabelle und `wartend_hl` 0 an allen Häfen von C, WHEN `fuellung_pm` gerechnet wird, THEN gilt: K 20 + K 40 ergibt 250, keine leere Linie; K 20 + K 30 ergibt 208, leere Linie; K 30 + H 30 ergibt 143, leere Linie (nach Kapazität gewichtet); K 0 mit 1 K in Überführung und 1 K `ausscheidend` ergibt `n_fahrt` 1, keine Aussage, keine Division.
- [x] **AC-3 (Zeile Wartebedingung)** GIVEN K 20 + K 30 und an Hafen 3 `wartend_hl`(C) = 180, WHEN gerechnet wird, THEN ist `fuellung_pm` 208, aber es gibt keine leere Linie.
- [x] GIVEN dieselben Eingaben zweimal, WHEN gerechnet wird, THEN ist das Ergebnis gleich; es gibt keinen gespeicherten Vorwert (Edge Case „Füllung pendelt“).

---

## Implementation Notes

- Ergänzt `BrennpunkteFormeln` aus Story 003; `ladung_teu`, `zustand`, `ausscheidend` kommen aus der Schiffe-Lesesicht, `kapazitaet` aus den Weltdaten.
- Größtes Produkt 1000 · Flotte · 300, weit unter 2^63; kein Überlaufschutz nötig, aber Test mit großer Flotte.

---

## Out of Scope

- Story 005: `schwere_leer`
- Story 007: Verdeckung „Linie aus dem Takt“ vor „leere Linie“

---

## Files

- `src/systeme/brennpunkte/brennpunkte_formeln.gd`
- `tests/unit/brennpunkte/brennpunkte_formel_fuellung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_formel_fuellung_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests grün

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-003-formel-wartend-hl-und-frachtberg.md`
- Unlocks: `production/epics/brennpunkte/story-005-formeln-schwere.md`

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing. AC-3 Zeilen: `test_k20_k40_ergibt_250_keine_leere_linie`, `test_k20_k30_ergibt_208_leere_linie`, `test_k30_h30_ergibt_143_gewichtet`, `test_unter_leer_min_schiffe_keine_aussage_keine_division`. Wartebedingung: `test_frachtberg_an_einem_hafen_verhindert_leere_linie`. Kein Vorwert: `test_gleiche_eingaben_gleiches_ergebnis_ohne_vorwert`. Große Flotte: `test_grosse_flotte_ohne_ueberlauf`.
**Deviations**: None
**Test Evidence**: `tests/unit/brennpunkte/brennpunkte_formel_fuellung_test.gd` (9 Tests, grün)
**Reviewed by**: self, no independent review (kein Engine-Helper-Agent verfügbar)
**Suite**: 2602 Tests, 7 Fehlschläge in fremden Bahnen (schiffe_zuteilen_ueberfuehrung, fracht_ladung_holen, simulationskern_fehler_melden-Scan auf schiffe_zuteilung.gd:46), nicht aus dieser Story.

## Calls beyond the design
- Der Aufrufer filtert die Schiffe in Fahrt (ohne Überführung und `ausscheidend`); `n_fahrt` ist die Feldlänge. `leere_linie` ist ohne Schiffe false · kept 2026-12-14
- `frachtberg_an_einem_hafen` kommt als bool von außen (rohe Schwelle über `ist_frachtberg`) · kept 2026-12-14
- `fuellung_pm` bei Σ kapazitaet = 0 ergibt 0 über `rund_div` und zählt den Fehlerzähler · kept 2026-12-14
