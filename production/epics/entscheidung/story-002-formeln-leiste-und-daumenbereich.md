# Story 002: Formeln Leiste und Daumenbereich

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Formeln `leiste_gesamt`, `pille_b`, `daumen_oben`; Regel 7; Edge Case kleine Bilder; AC-1, AC-2, AC-3, AC-29)
**Requirement**: `TR-oberflaeche-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Reine Rechenstory: Höhe der Leiste, Breite der Pillen und die Grenze `daumen_oben` aus Bildmaß und Safe Area. `safe_o` und `safe_u` kommen vom Host aus der `PlattformLage`; die Formeln nehmen sie als Eingabe und rechnen ohne Godot-Knoten.

**ADR Governing Implementation**: ADR-0009: Web-Plattform-Bündel (§4 Safe Area); ADR-0007: Darstellung (§7)
**ADR Decision Summary**: Der Host liefert `safe_o`/`safe_u` als Felder der `PlattformLage` (iOS Safari und Home-Screen-App); die Darstellung rechnet daraus, ruft `JavaScriptBridge` nie selbst.
**ADR Version**: ADR-0009 2026-12-14; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API in den Formeln; Werte als `float` in dp, Toleranz ±0,5 dp.

**Control Manifest Rules (this layer)**:
- Required: Werte data-driven (`assets/data/darstellung/`), Startwerte aus den Tuning Knobs des GDD.
- Forbidden: `JavaScriptBridge` in der Darstellung.
- Guardrail: Bedienelemente mindestens 44 × 44 dp.

---

## Acceptance Criteria

- [x] **AC-1** (`leiste_gesamt`) **GIVEN** `EO_REF` und `EO_SE`, **WHEN** die Leiste gemessen wird, **THEN** ist sie 106 und 72 dp hoch. Mit der Untergrenze `leiste_h` = 56 bei `EO_REF` ist sie 90 dp, die Pillen sind 44 dp hoch.
- [x] **AC-2** (`pille_b`) **GIVEN** `EO_REF` und `EO_KLEIN`, **WHEN** die Leiste aufgebaut wird, **THEN** ist jede Pille 114 dp beziehungsweise 90,7 dp breit.
- [x] **AC-3** (`daumen_oben`) **GIVEN** `EO_REF`, `EO_SE` und `EO_KLEIN`, **WHEN** `daumen_oben` gerechnet wird, **THEN** ist er für eine Oberfläche ohne Felder 555,7, 451,3 und 385,3 dp (Drittel; KO13). Mit `daumen_anteil` = 0,30 bei `EO_REF` ist er 581,1 dp. Für das Brennpunkt-Sheet von `BM_R` (`zeile_h` 60, 80 und 80; `liste_min` 60, die Höhe von „Hafen ansehen“ auf allen drei Bildern, UR17) ist er 506, 303 und 204 dp; bei `EO_SE` und `EO_KLEIN` ist `daumen_h` 364.
- [x] **AC-29** **GIVEN** `EO_KLEIN` mit 3 offenen Brennpunkten, **WHEN** die Leiste gezeichnet wird, **THEN** ist „3 Brennpunkte“ ungekürzt in Schriftgröße wie bei `EO_REF`, die Pille so breit wie ihr Text plus Rand, und Kontor und Nah sind je mindestens 44 dp breit.

---

## Implementation Notes

- Formeln wörtlich aus GDD Formulas (`leiste_gesamt`, `pille_b`, `daumen_oben`); Variablen und Grenzen aus deren Tabellen.
- `daumen_oben` hängt von der Oberfläche ab (ohne Felder: Drittel; mit Feldern: `bedien_h` aus Story 003 und `liste_min`).
- Reine Funktionen in einer `RefCounted`-Klasse, damit Unit-Tests ohne Szene laufen.

---

## Out of Scope

- Story 003: `bedien_h`, `sheet_oben`, `bogen_oben`, `zieh_zu`
- Story 023: Screenshot `eo-ruhe.png` (AC-35)

---

## Files

- `src/anzeige/oberflaeche/oberflaeche_masse.gd`
- `assets/data/darstellung/oberflaeche.json`
- `tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd`
- `tests/unit/entscheidungs_oberflaeche/oberflaeche_masse_leiste_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/oberflaeche_masse_leiste_test.gd`, grün.

**Status**: [x] Created, grün (2026-12-21)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/entscheidung/story-003-formeln-sheet-lage-und-zuziehen.md`


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 4/4 (AC-1, AC-2, AC-3, AC-29; Teile „Schriftgröße wie EO_REF“ und Anwendung in der Szene liegen bei Story 023)
**Deviations**: ADVISORY: Die Maße sind noch nicht in `oberflaeche.tscn` verdrahtet, und der Host liest `oberflaeche.json` noch nicht (Nachzug in Story 023 vermerkt). Offene Frage (an game-designer, 2026-12-21): Wie verhält sich die Leiste, wenn der Brennpunkte-Text auch dann nicht passt, wenn Kontor und Nah/Welt nur noch je 44 dp haben? Das GDD regelt das nicht. Vorläufige Lösung nach Entscheidung des Koordinators: Die Brennpunkte-Pille bleibt bei B − 2·rand_ui − 2·luecke − 2·bedien_min (184 dp auf 320 dp), die Leiste läuft nicht über, und der Text wird mit Auslassungszeichen gekürzt (`pillen_breiten`, `brennpunkte_text_gekuerzt`). Das GDD bleibt unverändert.
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/oberflaeche_masse_leiste_test.gd`, 13 Tests grün (eigener Lauf 2026-12-21, Exit 0)
**Reviewed by**: Code-Review durch Reviewer-Agent (cavecrew-reviewer) 2026-12-21; Befunde eingearbeitet oder unten als offen geführt

## Calls beyond the design
- Datenfelder `pille_h` 44, `pille_innenrand` 12, `bedien_min` 44, `titel_h` 44, `griff_h` 12 (GDD führt `griff_h` als constant) in `assets/data/darstellung/oberflaeche.json` · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `daumen_anteil` als 0.3333333333333333 im JSON (GDD 1/3) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `kf_oben`, `rand_oben` 24, `rand_oben_band` 44 sind Eingabewerte, nicht im JSON (gehören der Karte) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Brennpunkte-Pille wächst, sobald Text + 2·Innenrand > `pille_b`; keine feste 380-dp-Grenze (`oberflaeche_masse.gd`, `pillen_breiten`) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Vorläufig bei sehr langem Text: Brennpunkte-Pille gedeckelt, Text mit Auslassungszeichen (`pillen_breiten`, `brennpunkte_text_gekuerzt`) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `aus_text` prüft Typ, > 0, Anteile < 1, `pille_h` ≤ `leiste_h`, `rueckfahrt_ms` ganzzahlig ≥ 0; keine GDD-Bereiche (Muster `HinweisbandWerte`) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
