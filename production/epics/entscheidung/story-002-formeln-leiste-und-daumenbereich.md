# Story 002: Formeln Leiste und Daumenbereich

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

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

- [ ] **AC-1** (`leiste_gesamt`) **GIVEN** `EO_REF` und `EO_SE`, **WHEN** die Leiste gemessen wird, **THEN** ist sie 106 und 72 dp hoch. Mit der Untergrenze `leiste_h` = 56 bei `EO_REF` ist sie 90 dp, die Pillen sind 44 dp hoch.
- [ ] **AC-2** (`pille_b`) **GIVEN** `EO_REF` und `EO_KLEIN`, **WHEN** die Leiste aufgebaut wird, **THEN** ist jede Pille 114 dp beziehungsweise 90,7 dp breit.
- [ ] **AC-3** (`daumen_oben`) **GIVEN** `EO_REF`, `EO_SE` und `EO_KLEIN`, **WHEN** `daumen_oben` gerechnet wird, **THEN** ist er für eine Oberfläche ohne Felder 555,7, 451,3 und 385,3 dp (Drittel; KO13). Mit `daumen_anteil` = 0,30 bei `EO_REF` ist er 581,1 dp. Für das Brennpunkt-Sheet von `BM_R` (`zeile_h` 60, 80 und 80; `liste_min` 60, die Höhe von „Hafen ansehen“ auf allen drei Bildern, UR17) ist er 506, 303 und 204 dp; bei `EO_SE` und `EO_KLEIN` ist `daumen_h` 364.
- [ ] **AC-29** **GIVEN** `EO_KLEIN` mit 3 offenen Brennpunkten, **WHEN** die Leiste gezeichnet wird, **THEN** ist „3 Brennpunkte“ ungekürzt in Schriftgröße wie bei `EO_REF`, die Pille so breit wie ihr Text plus Rand, und Kontor und Nah sind je mindestens 44 dp breit.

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

- `src/anzeige/oberflaeche/oberflaeche_masse.gd` (neu), `assets/data/darstellung/oberflaeche.json` (neu)
- `tests/unit/entscheidungs_oberflaeche/oberflaeche_masse_leiste_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/oberflaeche_masse_leiste_test.gd`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/entscheidung/story-003-formeln-sheet-lage-und-zuziehen.md`
