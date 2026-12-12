# Story 010: Lader Stufe 2, Tabellen und feste Prüfreihenfolge

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-006`, `TR-weltdaten-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Stufe 2 schließt mit `region_ohne_hafen` und `distanz_tabelle` ab; die Reihenfolge `tabelle_leer`, `feld_fehlt`, `nicht_ganzzahlig`, `bereich`, `kennung`, `verweis`, `region_ohne_hafen`, `distanz_tabelle` gilt genau, und der Lader sortiert nach Kennung und Paar.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: Prüfreihenfolge genau einhalten; Lader sortiert, Dateireihenfolge ist bedeutungslos.
- Forbidden: `Dictionary`-Iteration über Regeldaten im Kern.
- Guardrail: Ein Verstoß ergibt nie ein Teilobjekt.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regeln 5, 8, 13, AC-13, AC-17):*

- [ ] Eine fehlende oder doppelte Distanzzeile, `hafen_a` ≥ `hafen_b` ergeben die Art `distanz_tabelle`; eine Region ohne Hafen ergibt `region_ohne_hafen`; eine leere Distanztabelle ergibt `tabelle_leer`.
- [ ] Ein Katalog mit je einem Verstoß jeder der acht Arten meldet in der Reihenfolge aus Regel 13 jeweils die erste Art, wenn die vorherigen behoben sind.
- [ ] `M` in verwürfelter Reihenfolge geladen und durchlaufen liefert Kennungen aufsteigend und Paare (1,2), (1,3), (1,4), (2,3), (2,4), (3,4); die Reihenfolge der Datei ändert den Abdruck nicht.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 5:*

Die Tabellenprüfung braucht gültige Kennungen und Verweise, deshalb steht sie hinter Story 009. `distanz_tabelle` prüft Lückenlosigkeit für n Häfen auf n(n−1)/2 Zeilen. Die Dreiecksregel und das Toleranzband laufen nicht auf dem Gerät (GDD Edge Cases).

---

## Out of Scope

- Story 011: Messung der Laufzeit.
- Story 017 bis 019: Geometrieprüfungen im Bauwerkzeug.

---

## Files

- `src/welt/lader.gd`
- `tests/unit/weltdaten/weltdaten_lader_tabellen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_lader_tabellen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-009-lader-bereiche-kennungen-verweise.md`
- Unlocks: `production/epics/weltdaten/story-011-lader-startbudget-messung.md`, `production/epics/weltdaten/story-023-integration-ladefehler-start.md`, `production/epics/weltdaten/story-024-integration-regeldatenwechsel.md`
