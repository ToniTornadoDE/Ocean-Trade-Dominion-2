# Story 003: Formeln Sheet-Lage, Abrechnungsbogen und Zuziehen

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Formeln `bedien_h`, `sheet_oben`, `bogen_oben`, `zieh_zu`; Regeln 4, 6, 10; Edge Case Kopf; AC-4, AC-5, AC-6, AC-7)
**Requirement**: `TR-oberflaeche-006`, `TR-oberflaeche-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Lage und Höhe jedes Sheets, des Abrechnungsbogens und die Schwelle, ab der ein Zug am Griff schließt. Die Story liefert die Werte, die Story 004 als Sheet-Oberkante an die Karte meldet.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 offene Sheets als Darstellungszustand; §5, §7 Antwortbudgets)
**ADR Decision Summary**: Offene Sheets und ihre Lage sind Darstellungszustand; eine Wahl ist im nächsten Bild sichtbar, der Griff folgt dem Finger 1:1.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Rückfahrt in 150 ms als Tween; bei reduzierter Bewegung ohne Übergang (Story 020 liefert den wirksamen Wert).

**Control Manifest Rules (this layer)**:
- Required: Werte data-driven; Darstellungszustand nur in der Darstellung.
- Forbidden: Spielzustand in der Darstellung.
- Guardrail: Toleranz ±0,5 dp.

---

## Acceptance Criteria

- [x] **AC-4** (`bedien_h`) **GIVEN** `BM_R` in `EO_REF`, **WHEN** das Brennpunkt-Sheet aufgebaut wird, **THEN** liegen die drei Felder und die Knopfzeile in den untersten 244 dp über der Safe Area (Oberkante des ersten Felds bei 566 dp); in der Knopfzeile stehen links „Kai bauen ›“, rechts „Maßnahme bestätigen“, je 175 dp breit.
- [x] **AC-5** (`sheet_oben`) **GIVEN** `EO_REF`, **WHEN** ein Sheet mit `inhalt_h` 314 dp, ein Sheet mit 100 dp, das Brennpunkt-Sheet von `BM_R` (Kopf 94) und das Kontor mit 9 Einträgen (Kopf 80) öffnen, **THEN** meldet 17 an `FAKE_KARTE` die Oberkanten 496, 570, 400 und 463,7 dp; beim Kontor zählt `unten_h` 254,3 statt 448, und der Kopf endet bei 555,7. Ein Sheet mit `inhalt_h` 600 dp erhält 271 dp, bei stehendem Hinweisband 291 dp (W3). **GIVEN** `EO_KLEIN`, **WHEN** das Brennpunkt-Sheet von `BM_R` öffnet, **THEN** meldet 17 die Oberkante 124 dp; die Titelzeile steht fest, die Lesezeilen scrollen in 24 dp bis 204 dp, und Felder, „Hafen ansehen“ und Knopfzeile bewegen sich dabei nicht. Bei `EO_SE` ist die Oberkante 223 dp.
- [x] **AC-6** (`bogen_oben`) **GIVEN** `EO_REF`, **WHEN** der Abrechnungsbogen öffnet, **THEN** liegt seine Oberkante bei 231 dp, und `FAKE_KARTE` erhält 231 als Sheet-Oberkante. Steht ein Hinweisband, sind es 251 dp (W3).
- [x] **AC-7** (`zieh_zu`) **GIVEN** `EO_REF` mit Sheet ab 496 dp, **WHEN** der Griff 94 dp und 95 dp nach unten gezogen und losgelassen wird, **THEN** fährt das Sheet beim ersten Mal in 150 ms zurück und schließt beim zweiten Mal. Ein Sheet ab 271 dp schließt erst ab 96 dp Zug, das Hafenwahl-Sheet (ab 570 dp) schon ab 72 dp Zug.

---

## Implementation Notes

- Formeln wörtlich aus GDD Formulas; `kopf_h` mit Lesezeilen in der Reihenfolge nach Regel 10 (Kasse, Beleg, Dispo-Band, Satz zur Folge, Nachweis-Warnung, „Ohne eigenen Nachweis“).
- Kopf höher als der Platz: nur die Lesezeilen scrollen, Titelzeile, Felder und Knopfzeile stehen fest (Edge Case).
- Erweiterung der Klasse aus Story 002, getrennte Testdatei.

---

## Out of Scope

- Story 004: Meldung der Oberkante bei Öffnen, Wechsel, Höhenwechsel, Schließen
- Story 023: Belege der Lage am Gerät

---

## Files

- `src/anzeige/oberflaeche/oberflaeche_masse.gd`
- `assets/data/darstellung/oberflaeche.json`
- `tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd`
- `tests/unit/entscheidungs_oberflaeche/oberflaeche_masse_sheet_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/oberflaeche_masse_sheet_test.gd`, grün.

**Status**: [x] Created, grün (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-002-formeln-leiste-und-daumenbereich.md`
- Unlocks: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 4/4 (AC-4 bis AC-7; Meldung an `FAKE_KARTE` in Story 004, Tween 150 ms in Story 004/020, Beschriftungen im Sheet-Aufbau)
**Deviations**: ADVISORY: wie Story 002, Maße noch nicht in der Szene verdrahtet (Story 023).
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/oberflaeche_masse_sheet_test.gd`, 15 Tests grün (eigener Lauf 2026-12-21, Exit 0)
**Reviewed by**: Code-Review durch Reviewer-Agent (cavecrew-reviewer) 2026-12-21; Befunde eingearbeitet oder unten als offen geführt

## Calls beyond the design
- `knopf_halb_b` = (B − 2·rand_ui − luecke)/2 als Formel für die 175 dp aus AC-4 · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `lesezeilen_sicht` = daumen_oben − sheet_oben − griff_h − titel_h (ergibt 24 dp aus AC-5) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `zeile_h` und `liste_min` sind Eingabewerte je Oberfläche, nicht im JSON · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `n_felder` nicht auf 3 begrenzt · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Untergrenze über Obergrenze: `maxf(lo, minf(x, hi))` statt `clampf` (GDD: untere Grenze gilt) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `rueckfahrt_ms` 150 als Datenfeld · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
