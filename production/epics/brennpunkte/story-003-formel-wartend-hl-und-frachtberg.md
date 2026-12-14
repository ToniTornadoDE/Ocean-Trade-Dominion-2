# Story 003: Formeln `wartend_hl` und `frachtberg_teu`

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Formulas `wartend_hl`, `frachtberg_teu`; Edge Cases „kein Weg“, „Bezugsklasse wechselt“; AC-1, AC-2)
**Requirement**: `TR-brennpunkte-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`wartend_hl` summiert je (Hafen, Linie) die wartenden TEU, deren Wegplan des Besitzers als erste Linie L nennt. Ladung mit „kein Weg“ zählt zu keiner Linie, die Richtung entfällt. `frachtberg_teu = rund_div(kap_bezug * frachtberg_pm, 1000)` mit der Bezugsklasse der Linie aus Liniennetz und Takt; ohne Schiffe gilt Küstenfrachter. Ein Frachtberg liegt vor, wenn `wartend_hl >= frachtberg_teu`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3); ADR-0001 (Ganzzahl-Pflicht)
**ADR Decision Summary**: Berechnete Lesesichten ohne Zustand sind reine Funktionen des Snapshots, ganzzahlig, Divisionen über `rund_div`, ohne Wirkung auf Zähler, Zufallsindex oder Fehlerzähler.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen; `rund_div` aus `src/kern/festkomma.gd`.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten.
- Required: Ganzzahlen, Divisionen über `rund_div`; Lesesicht als reine Funktion
- Forbidden: Fließkomma-Typen und -Literale; Lesen fremder Zustandsabschnitte (nur Lesesichten, ADR-0005 §7)

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [ ] **AC-1** GIVEN an Hafen 2 warten 150 TEU nach 3, 90 nach 5 und 40 TEU mit „kein Weg“, und die erste Linie ist für 3 B und für 5 D, WHEN `wartend_hl` gelesen wird, THEN gilt B = 150, D = 90, A = 0. Die 40 TEU zählen nirgends.
- [ ] **AC-2** GIVEN die Tabelle des GDD, WHEN `frachtberg_teu` und der Befund gerechnet werden, THEN gilt die Ergebnisspalte: K/1500 mit 180 ja, 179 nein (Schwelle 180); H/1500 mit 449 nein, 450 ja (Schwelle 450); K ohne Schiffe 180 ja; H/2000 mit 600 ja (Schwelle 600).

---

## Implementation Notes

- Reine statische Funktionen in `BrennpunkteFormeln`; Eingaben als Ganzzahlen, keine Lesesicht-Objekte, damit die Tests ohne Doubles laufen.
- Bezugsklasse und `kapazitaet` kommen aus Liniennetz- und Weltdaten-Lesesicht; die Formel bekommt nur `kap_bezug`.

---

## Out of Scope

- Story 004: `fuellung_pm` und leere Linie
- Story 006: Befund als Brennpunkt in der Lesesicht

---

## Files

- `src/systeme/brennpunkte/brennpunkte_formeln.gd`
- `tests/unit/brennpunkte/brennpunkte_formel_frachtberg_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_formel_frachtberg_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-002-testgeruest-bm1-und-doubles.md`
- Unlocks: `production/epics/brennpunkte/story-004-formel-fuellung-und-leere-linie.md`
