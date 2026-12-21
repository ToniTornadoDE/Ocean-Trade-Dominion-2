# Story 003: Formeln Maßstab, Nahsicht-Versatz, Auto-Versatz und Ringüberlappung

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 3 bis 5, 7, 14; Formeln `massstab_ue`, `nah_versatz`, `auto_versatz`, `ringe_ueberlappen`; AC-1, AC-2, AC-3, AC-6)
**Requirement**: `TR-karte-009` (Formel mit `safe_o`, `safe_u`), Teil von `TR-karte-004` (Klemmung beim Ziehen) und `TR-karte-008` (Auto-Versatz)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Vier reine Funktionen ohne Knoten: Sie rechnen Kartenfläche, Maßstab, geklemmten Versatz der Nahsicht, den Versatz über einem Sheet und ob zwei Ringstapel überlappen. Die Integration (wann sie laufen) liegt in den Stories 010 und 011.

**ADR Governing Implementation**: ADR-0009: Web-Plattform-Bündel (§4 Safe Area); ADR-0007 (§1 Darstellungszustand)
**ADR Decision Summary**: `safe_o` und `safe_u` kommen als Teil der unveränderlichen `PlattformLage` vom Host; jede Änderung löst `lage_geaendert` aus. Die Karte hält Ausschnitt und Versatz als eigenen Darstellungszustand.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: reine GDScript-Rechnung; Risiko aus ADR-0009 (Safe-Area-Werte im Web nur über CSS gemessen, Gerätelauf offen).

**Control Manifest Rules (this layer)**:
- Required: Gameplay- und Darstellungswerte aus Daten (`rand_seite`, `rand_oben`, `rand_oben_band`, `nah_faktor`, `fokus_luft`, `ring_luft`), nie hart im Code.
- Forbidden: `JavaScriptBridge` direkt; Safe Area nur aus `PlattformLage`.

---

## Acceptance Criteria

*From GDD `design/gdd/karte-und-netzdarstellung.md`, scoped to this story:*

- [ ] **AC-1** (`massstab_ue`) **GIVEN** `KN_REF`, **WHEN** der Maßstab gerechnet wird, **THEN** ist er 0,790, und die Welt steht mit 40,9 dp Rand links und rechts; ihr oberer Rand liegt bei 71 dp (Safe Area 47 plus `rand_oben` 24). Mit stehendem Hinweisband ist er 0,767, und der obere Rand liegt bei 91 dp (`rand_oben_band` 44; W3). Mit 375 × 667 und Safe Area 20 und 0 ist er 0,653, mit 320 × 568 (Safe Area 20 und 0) 0,536; es gibt keine Untergrenze.
- [ ] **AC-2** (`nah_versatz`) **GIVEN** `KN_REF` in der Nahsicht (`s_n` 1,581), **WHEN** `vx` auf −300, auf 50 und auf die Mitte Hamburg gesetzt wird, **THEN** ergibt sich −246,4, 20 und −108,5. Mit einer Fake-Kartenfläche von 700 dp Breite steht die Welt waagrecht mittig.
- [ ] **AC-3** (`auto_versatz`) **GIVEN** `KN_REF` und ein Fokus-Rechteck 160 bis 520, **WHEN** `FAKE_17` die Sheet-Oberkante 470 meldet, **THEN** ist `dy` −66. Liegt das Rechteck schon frei (100 bis 300), ist `dy` 0. Ist es höher als der freie Teil (100 bis 700), ist `dy` −29 (Oberkante an `kf_oben` 71).
- [ ] **AC-6** (`ringe_ueberlappen`) **GIVEN** Hamburg und Rotterdam mit eigenen wendenden Linien, **WHEN** bei den Maßstäben 0,790, 0,653 und 0,536 gerechnet wird, **THEN** ist das Ergebnis falsch, wahr und wahr. Bei genau 40 dp Abstand ist es falsch.

---

## Implementation Notes

- `massstab_ue = min((B − 2·rand_seite) / 390, (H − safe_o − rand_o − leiste_h − safe_u) / 844)`; `rand_o` = `rand_oben_band` bei stehendem Hinweisband, sonst `rand_oben`. `leiste_h` gehört System 17 (Registry), die Karte liest ihn als Eingabe.
- `nah_versatz`: `s_n = nah_faktor · massstab_ue`; `vx' = clamp(vx, kf_rechts − 390·s_n, kf_links)`, sonst mittig; senkrecht gleich mit 844. Harte Klemmung, kein Gummiband.
- `auto_versatz`: `frei_u = sheet_oben − fokus_luft`; `dy = clamp(0, kf_oben − r_oben, frei_u − r_unten)`, wenn das Rechteck passt, sonst `kf_oben − r_oben`. Liegt `sheet_oben` unter `kf_oben` + 44, gilt „passt nicht“.
- `ringe_ueberlappen = |p1 − p2| < 2 · r_stapel + ring_luft` mit `r_stapel` 19; nur für Hafenpaare mit mindestens einer dort wendenden eigenen Linie.
- Toleranzen der Tests: ±0,5 dp, Maßstäbe ±0,001 (GDD Fixtures).

---

## Out of Scope

- Story 010: Neuberechnung bei Bildmaß-Änderung, Zentrieren der Nahsicht
- Story 011: Übergang 200 ms und Fokus-Rechteck aus freigestellten Elementen
- Story 005: Darstellung „ein Ring und Ziffer“ in der Platzwahl

---

## Files

- `src/anzeige/karte/karte_formeln.gd` (neu)
- `assets/data/darstellung/karte.json` (neu; Darstellungswerte der Karte, Tuning Knobs außer `platzwahl_bild_us`)
- `tests/unit/karte/karte_formeln_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_formeln_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-001-kartenknoten-liest-nur-snapshots.md`
- Unlocks: `production/epics/karte/story-010-nahsicht-welt-und-bildmass.md`, `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`
