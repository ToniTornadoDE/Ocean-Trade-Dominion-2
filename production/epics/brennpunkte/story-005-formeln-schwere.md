# Story 005: Formeln der Schwere: Frachtberg, Takt, leere Linie

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Formulas `schwere_frachtberg`, `schwere_takt`, `schwere_leer`; AC-4)
**Requirement**: `TR-brennpunkte-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Alle Schwere-Werte liegen auf einer Skala mit 1000 an der Schwelle. `schwere_frachtberg = rund_div(wartend_hl * 1000, frachtberg_teu)`. `schwere_takt` ist das Maximum über beide Richtungen und drei Teile (`teil_mittel`, `teil_frueh`, `teil_still`); jeder Teil zählt nur, wenn seine Bedingung in der `lage`-Formel von Liniennetz und Takt erfüllt ist, sonst 0. `schwere_leer = 1000 + rund_div((leer_schwelle_pm − fuellung_pm) * 1000, leer_schwelle_pm)`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3); ADR-0001 (Ganzzahl-Pflicht)
**ADR Decision Summary**: Reine, ganzzahlige Funktionen des Snapshots; Divisionen über `rund_div`; größtes Produkt bleibt unter 2^63.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 64-Bit-`int` in GDScript; im Web-Build gleiches Ergebnis in Chromium und Safari (Grenzfall `t_jetzt` 2^33 − 1).

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten.
- Required: Ganzzahlen, `rund_div`; Bedingungen der Lage aus Liniennetz und Takt, nicht neu erfunden
- Forbidden: Fließkomma

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [ ] **AC-4 (Frachtberg, leere Linie)** GIVEN die Tabelle, WHEN gerechnet wird, THEN gilt: `schwere_frachtberg` 360/180 = 2000, 180/180 = 1000, 181/180 = 1006; `schwere_leer` bei `fuellung_pm` 208 / 0 / 249 = 1168 / 2000 / 1004.
- [ ] **AC-4 (Takt-Teile)** GIVEN die Tabelle, WHEN gerechnet wird, THEN gilt: `teil_mittel` (Summe 172800, 6 Einträge, Takt 21600) = 1067, bei Summe 162000 / 162001 = 0 / 1000; `teil_frueh` bei min(Abstände) 27000 / 27001 = 0 / 1000; `teil_still` bei 60000 / 43200 / 43201 s = 1389 / 0 / 1000; bei `letzte_abfahrt` = `KEINE` 0.
- [ ] **AC-4 (Maximum, Grenze)** GIVEN Teile 1067 und 1389 in verschiedenen Richtungen, THEN ist `schwere_takt` 1389. GIVEN `t_jetzt` 2^33 − 1, `letzte_abfahrt` 0, Takt 21600, THEN entsteht kein Überlauf, und das Ergebnis ist im Headless-Lauf gleich dem Referenzwert.

---

## Implementation Notes

- Die Bedingungen (`>` statt `rund_div`-Vergleich) aus der `lage`-Formel von Liniennetz und Takt übernehmen; Fensterwerte kommen aus dessen Lesesicht (`liniennetz/story-019`, `-020`, `-022`).
- Der Teil „gleich in Chromium und Safari“ wird in Story 018 im Web-Build geprüft.

---

## Out of Scope

- Story 008: Ordnung der Liste nach Schwere
- Story 018: Web-Build-Vergleich

---

## Files

- `src/systeme/brennpunkte/brennpunkte_formeln.gd`
- `tests/unit/brennpunkte/brennpunkte_formel_schwere_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_formel_schwere_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-004-formel-fuellung-und-leere-linie.md`, `production/epics/liniennetz/story-019-lage-fensterurteil.md`, `production/epics/liniennetz/story-020-lage-stillstand-und-grund.md`
- Unlocks: `production/epics/brennpunkte/story-006-lesesicht-befunde-je-besitzer.md`
